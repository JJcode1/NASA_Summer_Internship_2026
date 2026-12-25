function wind_lidar_viewer()
    % =========================================================================
    % Wind LiDAR .hpl Graph (Distance vs. Elevation Angle)
    % Colored by Wind Speed (Radial & Horizontal Components)
    % Automated Sweep/Frame Detection UI with Play/Pause & Jump functionality
    % =========================================================================

    clear; clc; close all;

    % 1. Setup Parameters
    filename = 'User1_264_20250731_143046.hpl';
    numHeaderLines = 17; % The actual data starts on line 18
    numGates = 400;      % Number of gates per ray
    gate_length = 2.0;   % Range gate length in meters

    % Colorbar Limits (Clamps the colors to increase contrast)
    colorMin = -1;
    colorMax = 0.5;

    % 2. Read the Large Dataset Efficiently
    disp('Loading 10+ million lines... This may take a minute or two.');
    rawData = readmatrix(filename, 'NumHeaderLines', numHeaderLines, 'FileType', 'text');

    % 3. Parse the Hierarchical Data
    disp('Parsing hierarchical structure...');
    totalLines = size(rawData, 1);
    headerIndices = 1:(numGates + 1):totalLines; 

    % Extract the Decimal Time and Elevation Angle
    rayTimes = rawData(headerIndices, 1);
    rayElevations = rawData(headerIndices, 3);

    % --- AUTOMATED SWEEP/FRAME DETECTION LOGIC ---
    disp('Detecting physical elevation sweeps...');
    numRays = length(rayElevations);
    rayFrames = ones(numRays, 1);
    current_frame = 1;
    prev_el = rayElevations(1);
    scan_dir = NaN; 

    for k = 2:numRays
        el = rayElevations(k);
        if isnan(scan_dir) && el ~= prev_el
            scan_dir = el > prev_el;
        end
        if ~isnan(scan_dir)
            if (scan_dir && el < prev_el) || (~scan_dir && el > prev_el)
                current_frame = current_frame + 1; 
                scan_dir = ~scan_dir;              
            end
        end
        rayFrames(k) = current_frame;
        prev_el = el;
    end
    totalFrames = current_frame;
    fprintf('Detected %d complete sweeps (frames).\n', totalFrames);

    % Create boolean mask and extract gate data
    isDataRow = true(totalLines, 1);
    isDataRow(headerIndices) = false;
    gateData = rawData(isDataRow, :);

    % Expand Variables 
    expandedTimes = repelem(rayTimes, numGates);
    expandedElevations = repelem(rayElevations, numGates);
    expandedFrames = repelem(rayFrames, numGates);

    rangeGate = gateData(:, 1);
    velocity_radial = gateData(:, 2);
    
    % --- REVISION: Multiply to find the horizontal vector component ---
    velocity_horizontal = velocity_radial .* cosd(expandedElevations);

    % Calculate Distance 
    distance = (gate_length / 2) + (3 * rangeGate); 

    % 4. Create the Base Plot UI
    fig = figure('Name', 'Wind LiDAR Interactive Frame Graph', 'Position', [100, 100, 1000, 600]);
    
    % --- UI REVISION: Push the plot down to leave a clean control banner at the top ---
    axes('Position', [0.08, 0.1, 0.82, 0.75]); 
    hold on;
    colormap('jet'); 

    % Initialize empty plots 
    hScatter = scatter(NaN, NaN, 15, NaN, 'filled');
    hLine = surface([NaN, NaN], [NaN, NaN], [NaN, NaN], [NaN, NaN], ...
        'FaceColor', 'none', 'EdgeColor', 'flat', 'LineWidth', 2.5);

    % Format the Plot
    title('Wind LiDAR: Elevation Angle vs. Distance');
    xlabel('Distance (meters)');
    ylabel('Elevation Angle (Degrees)');
    xlim([50, 300]); 
    caxis([colorMin, colorMax]); 
    cb = colorbar;
    ylabel(cb, 'Windspeed (m/s)');
    grid on; box on;

    % 5. Build the UI Controls 
    currentFrameIdx = 1; 
    isPlaying = false;   

    uicontrol('Style', 'pushbutton', 'String', '<< Prev', ...
        'Units', 'normalized', 'Position', [0.02 0.93 0.07 0.05], ...
        'Callback', @(~,~) changeFrame(-1));

    uicontrol('Style', 'pushbutton', 'String', 'Next >>', ...
        'Units', 'normalized', 'Position', [0.10 0.93 0.07 0.05], ...
        'Callback', @(~,~) changeFrame(1));
        
    btnPlay = uicontrol('Style', 'pushbutton', 'String', 'Play', ...
        'Units', 'normalized', 'Position', [0.18 0.93 0.06 0.05], ...
        'Callback', @(~,~) togglePlay());

    uicontrol('Style', 'text', 'String', 'Jump:', ...
        'Units', 'normalized', 'Position', [0.25 0.92 0.04 0.05], ...
        'FontSize', 10, 'FontWeight', 'bold');

    editFrame = uicontrol('Style', 'edit', 'String', num2str(currentFrameIdx), ...
        'Units', 'normalized', 'Position', [0.30 0.93 0.05 0.05], ...
        'Callback', @goToFrame);

    txtTotal = uicontrol('Style', 'text', 'String', sprintf('/ %d', totalFrames), ...
        'Units', 'normalized', 'Position', [0.36 0.925 0.05 0.05], ...
        'FontSize', 10, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');

    dropdownMetric = uicontrol('Style', 'popupmenu', ...
        'String', {'Radial Component (Raw)', 'Horizontal Component (Vector)'}, ...
        'Units', 'normalized', 'Position', [0.43 0.93 0.22 0.05], ...
        'Callback', @(~,~) renderPlot());

    dropdownType = uicontrol('Style', 'popupmenu', ...
        'String', {'Combo (Both)', 'Scatter Plot Only', 'Line Graph Only'}, ...
        'Units', 'normalized', 'Position', [0.66 0.93 0.16 0.05], ...
        'Callback', @(~,~) renderPlot());

    % --- NEW: README Button ---
    uicontrol('Style', 'pushbutton', 'String', 'README', ...
        'Units', 'normalized', 'Position', [0.85 0.93 0.08 0.05], ...
        'FontWeight', 'bold', 'BackgroundColor', [0.85 0.95 1], ...
        'Callback', @(~,~) showReadme());

    % Initial Render
    renderPlot();

    % =========================================================================
    % Nested Functions for UI Interactivity 
    % =========================================================================
    
    function showReadme()
        % Text array for the README dialog
        readmeText = { ...
            'WIND LIDAR INTERACTIVE VIEWER', ...
            '========================================', ...
            'OVERVIEW:', ...
            'This tool loads, processes, and visualizes large Wind LiDAR data sets (.hpl files).', ...
            'It creates an interactive graph plotting distance vs. elevation angle, colored by wind speed.', ...
            '', ...
            'KEY FEATURES:', ...
            '- Automated Sweep Detection: Automatically groups data into physical sweeps (frames).', ...
            '- Interactive Playback: Play, Pause, step backward/forward, or jump to a specific frame.', ...
            '- Dual Metrics: Toggle between raw Radial Component and calculated Horizontal Component.', ...
            '- Customizable Views: View as a Combo, Scatter Plot, or Line Graph.', ...
            '', ...
            'HOW TO USE:', ...
            '1. Use the controls on the left to navigate through the frames.', ...
            '2. Use the drop-down menus to adjust the data metric and visual style.', ...
            '', ...
            'DATA CONFIGURATION:', ...
            'To load a different file or alter parameters (like header lines or range gates), ', ...
            'open this script in the MATLAB Editor and modify the variables in the "1. Setup Parameters" section.' ...
        };
        % Create the help dialog box
        helpdlg(readmeText, 'README - Wind LiDAR Viewer');
    end

    function changeFrame(step)
        stopPlayback();
        newFrame = currentFrameIdx + step;
        if newFrame >= 1 && newFrame <= totalFrames
            currentFrameIdx = newFrame;
            set(editFrame, 'String', num2str(currentFrameIdx));
            renderPlot();
        end
    end

    function goToFrame(src, ~)
        stopPlayback();
        val = str2double(src.String);
        if ~isnan(val) && val >= 1 && val <= totalFrames
            currentFrameIdx = round(val);
            renderPlot();
        else
            set(editFrame, 'String', num2str(currentFrameIdx)); 
        end
    end

    function stopPlayback()
        isPlaying = false;
        if isvalid(btnPlay)
            set(btnPlay, 'String', 'Play');
        end
    end

    function togglePlay()
        isPlaying = ~isPlaying;
        if isPlaying
            set(btnPlay, 'String', 'Pause');
            while isPlaying && currentFrameIdx < totalFrames
                currentFrameIdx = currentFrameIdx + 1;
                set(editFrame, 'String', num2str(currentFrameIdx));
                renderPlot();
                drawnow; 
                pause(0.25); 
                if ~isvalid(fig); break; end
            end
            if currentFrameIdx == totalFrames
                stopPlayback();
            end
        else
            set(btnPlay, 'String', 'Play');
        end
    end

    function renderPlot()
        typeVal = dropdownType.Value;
        metricVal = dropdownMetric.Value; 
        
        idx = (expandedFrames == currentFrameIdx);
        dist_f = distance(idx);
        elev_f = expandedElevations(idx);
        
        if metricVal == 1
            vel_f = velocity_radial(idx);
            ylabel(cb, 'Radial Windspeed (m/s)');
        else
            vel_f = velocity_horizontal(idx);
            ylabel(cb, 'Horizontal Windspeed Vector (m/s)');
        end
        
        if isempty(dist_f)
            title(sprintf('Frame %d | No Data', currentFrameIdx));
            return;
        end
        
        time_start = min(expandedTimes(idx));
        time_end   = max(expandedTimes(idx));
        
        ray_jumps = find(diff(dist_f) < 0);
        vel_f(ray_jumps) = NaN;
        
        title(sprintf('Frame %d | Time: %.4f to %.4f | Elev vs. Dist', ...
            currentFrameIdx, time_start, time_end));
        
        if typeVal == 1 || typeVal == 2
            set(hScatter, 'XData', dist_f, 'YData', elev_f, 'CData', vel_f, 'Visible', 'on');
        else
            set(hScatter, 'Visible', 'off');
        end
        
        if typeVal == 1 || typeVal == 3
            z = zeros(size(dist_f));
            set(hLine, 'XData', [dist_f, dist_f], 'YData', [elev_f, elev_f], ...
                'ZData', [z, z], 'CData', [vel_f, vel_f], 'Visible', 'on');
        else
            set(hLine, 'Visible', 'off');
        end
        
        ylim([min(elev_f)-1, max(elev_f)+1]);
    end
end