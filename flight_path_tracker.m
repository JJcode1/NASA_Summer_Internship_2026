function AnimateFlightData()
    % Initialize empty data variables
    data = table();
    timeData = [];
    isPlaying = false;
    needsLimitUpdate = false; 
    
    % --- Lidar Setup & Constants ---
    lidar1_lat = 34.9874026;
    lidar1_lon = -117.8620536;
    
    lidar2_lat = 34.98436528;
    lidar2_lon = -117.8630676;
    
    % Absolute ground height of the Lidars
    lidar_ground_height = 662.11; % meters
    
    % Scan Parameters
    scan_azimuth = 134.41; % Fixed azimuth in degrees
    scan_range = 3000;     % Fixed length for the 2D directional line (meters)
    
    % Constants for rough Earth degree-to-meter conversion
    meters_per_lat_deg = 111139;
    
    % Create the main UI figure
    fig = uifigure('Name', 'Flight Path Animator', 'Position', [100, 100, 900, 650]);
    
    % UI Components: Load File Button, Label, and New README Button
    btnLoad = uibutton(fig, 'Position', [50, 600, 100, 30], 'Text', 'Load Data...', ...
        'ButtonPushedFcn', @(src, event) loadDataFile());
    
    % Shortened the label width to make room for the README button
    lblFileName = uilabel(fig, 'Position', [160, 600, 580, 30], 'Text', 'No file loaded.', ...
        'FontWeight', 'bold');
        
    % --- NEW: README Button ---
    btnReadme = uibutton(fig, 'Position', [750, 600, 100, 30], 'Text', 'README', ...
        'FontWeight', 'bold', 'BackgroundColor', [0.85 0.95 1], ...
        'ButtonPushedFcn', @(src, event) showReadme());
    
    % Create axes for plotting
    ax = uiaxes(fig, 'Position', [50, 160, 800, 430]);
    title(ax, 'Aircraft Flight Path with Lidars');
    xlabel(ax, 'Longitude');
    ylabel(ax, 'Latitude');
    zlabel(ax, 'Relative Altitude (meters)'); % Updated Label
    grid(ax, 'on');
    view(ax, 3); % Set 3D view
    hold(ax, 'on');
    
    % UI Components: Dropdown for Data Type (Standard vs Geodetic)
    uilabel(fig, 'Position', [50, 110, 150, 22], 'Text', 'Coordinate System:');
    ddSystem = uidropdown(fig, 'Position', [180, 110, 200, 22], ...
        'Items', {'Standard (Latitude/Longitude/HAE)', 'Geodetic (Geodetic Lat/Lon/Alt)'}, ...
        'ValueChangedFcn', @(src, event) configChanged(), ...
        'Enable', 'off');

    % UI Components: Dropdown for Sensor Channel
    uilabel(fig, 'Position', [400, 110, 150, 22], 'Text', 'Sensor Channel:');
    ddChannel = uidropdown(fig, 'Position', [500, 110, 200, 22], ...
        'Items', {'Sensor Channel 1 (c1)', 'Sensor Channel 2 (c2)', 'Sensor Channel 3 (c3)'}, ...
        'ValueChangedFcn', @(src, event) configChanged(), ...
        'Enable', 'off');

    % UI Components: Play and Pause Buttons
    btnPlay = uibutton(fig, 'Position', [50, 65, 80, 30], 'Text', 'Play', ...
        'ButtonPushedFcn', @(src, event) playAnimation(), ...
        'Enable', 'off');
    btnPause = uibutton(fig, 'Position', [140, 65, 80, 30], 'Text', 'Pause', ...
        'ButtonPushedFcn', @(src, event) pauseAnimation(), ...
        'Enable', 'off');

    % UI Components: Slider for time toggle/animation
    uilabel(fig, 'Position', [240, 70, 100, 22], 'Text', 'Time Frame:');
    timeSlider = uislider(fig, 'Position', [320, 80, 400, 3], ...
        'Limits', [1, 2], ... 
        'Value', 1, ...
        'MajorTicks', [], ...
        'ValueChangedFcn', @(src, event) updatePlotFromSlider(), ...
        'Enable', 'off');
    
    % Display current timestamp
    lblTime = uilabel(fig, 'Position', [740, 70, 150, 22], 'Text', '--:--:--');

    % Initialize plot objects
    pathLine = plot3(ax, NaN, NaN, NaN, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Flight Path');
    currentPoint = plot3(ax, NaN, NaN, NaN, 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 8, 'DisplayName', 'Aircraft');
    
    % Initialize Lidar objects (Red and Purple Triangles)
    lidar1Point = plot3(ax, NaN, NaN, NaN, '^', 'Color', 'r', 'MarkerFaceColor', 'r', 'MarkerSize', 8, 'DisplayName', 'Lidar 1');
    lidar2Point = plot3(ax, NaN, NaN, NaN, '^', 'Color', [0.5, 0.0, 0.5], 'MarkerFaceColor', [0.5, 0.0, 0.5], 'MarkerSize', 8, 'DisplayName', 'Lidar 2');
    
    % Initialize Lidar 2D Directional Lines (Dashed)
    lidar1Line = plot3(ax, NaN, NaN, NaN, '--', 'Color', 'r', 'LineWidth', 1.5, 'DisplayName', 'L1 Direction');
    lidar2Line = plot3(ax, NaN, NaN, NaN, '--', 'Color', [0.5, 0.0, 0.5], 'LineWidth', 1.5, 'DisplayName', 'L2 Direction');

    legend(ax, 'show', 'Location', 'northeast');

    % --- Callbacks & Helper Functions ---
    
    function showReadme()
        % Text array for the README dialog
        readmeText = { ...
            'FLIGHT PATH ANIMATOR', ...
            '========================================', ...
            'OVERVIEW:', ...
            'This tool allows you to load flight data (.csv or .xlsx) and animate the', ...
            'aircraft''s 3D flight path relative to fixed ground stations (Lidars).', ...
            '', ...
            'KEY FEATURES:', ...
            '- 3D Visualization: View the aircraft path in a 3-dimensional space.', ...
            '- Relative Altitude: Automatically subtracts the Lidar ground height so the', ...
            '  ground is normalized to 0 meters relative to the sensors.', ...
            '- Lidar Ground Stations: Displays fixed locations and their 2D scan directional', ...
            '  lines on the ground.', ...
            '- Flexible Data Input: Toggle between Standard or Geodetic coordinate systems', ...
            '  and switch between different sensor channels dynamically.', ...
            '', ...
            'HOW TO USE:', ...
            '1. Click "Load Data..." to select your flight track file.', ...
            '2. Adjust the Coordinate System and Sensor Channel drop-downs if necessary.', ...
            '3. Use the Play/Pause buttons or scrub the Time Frame slider to animate the flight.', ...
            '', ...
            'CONFIGURATION:', ...
            'To adjust Lidar coordinates, absolute ground height, or scanner azimuth/range, ', ...
            'open the script in the MATLAB Editor and update the "Lidar Setup & Constants" section.' ...
        };
        % Create the help dialog box
        helpdlg(readmeText, 'README - Flight Path Animator');
    end

    function loadDataFile()
        [file, path] = uigetfile({'*.xlsx;*.csv', 'Data Files (*.xlsx, *.csv)'}, 'Select Flight Data File');
        if isequal(file, 0); return; end
        
        fullFileName = fullfile(path, file);
        lblFileName.Text = ['Loading: ', file, '...'];
        drawnow;
        
        try
            data = readtable(fullFileName);
            try
                timeData = datetime(data.synchronized_utc, 'InputFormat', 'yyyy-MM-dd HH:mm:ss.SSSSSSXXX', 'TimeZone', 'UTC');
            catch
                timeData = datetime(data.synchronized_utc);
            end
            
            timeSlider.Limits = [1, height(data)];
            timeSlider.Value = 1;
            
            ddSystem.Enable = 'on'; ddChannel.Enable = 'on';
            btnPlay.Enable = 'on'; btnPause.Enable = 'on';
            timeSlider.Enable = 'on';
            
            lblFileName.Text = ['Loaded: ', fullFileName];
            
            needsLimitUpdate = true;
            updatePlot();
            
        catch ME
            lblFileName.Text = 'Error loading file.';
            uialert(fig, ME.message, 'File Load Error');
        end
    end

    function configChanged()
        needsLimitUpdate = true;
        updatePlot();
    end

    function playAnimation()
        if isempty(data); return; end
        isPlaying = true;
        timeSlider.Enable = 'off'; btnLoad.Enable = 'off'; 
        
        while isPlaying && timeSlider.Value < timeSlider.Limits(2)
            timeSlider.Value = timeSlider.Value + 1;
            updatePlot();
            drawnow limitrate; 
            pause(0.1); 
        end
        
        isPlaying = false;
        timeSlider.Enable = 'on'; btnLoad.Enable = 'on';
    end

    function pauseAnimation()
        isPlaying = false;
        timeSlider.Enable = 'on'; btnLoad.Enable = 'on';
    end

    function updatePlotFromSlider()
        isPlaying = false; 
        updatePlot();
    end

    function updatePlot()
        if isempty(data); return; end
        
        sysIdx = ddSystem.Value;
        chanIdx = ddChannel.Value;
        
        if contains(chanIdx, 'c1'); suffix = '_c1';
        elseif contains(chanIdx, 'c2'); suffix = '_c2';
        else; suffix = '_c3'; end
        
        if contains(sysIdx, 'Standard')
            latCol = ['latitude', suffix]; lonCol = ['longitude', suffix]; altCol = ['altitude_hae', suffix];
        else
            latCol = ['geodeticlatitude', suffix]; lonCol = ['geodeticlongitude', suffix]; altCol = ['geodeticaltitude', suffix];
        end
        
        lat = data.(latCol); lon = data.(lonCol);
        
        % Convert altitude to meters, then subtract Lidar ground height to make it relative (0-based)
        alt_meters_absolute = data.(altCol) * 0.3048; 
        alt_relative = alt_meters_absolute - lidar_ground_height;
        
        idx = round(timeSlider.Value);
        lblTime.Text = char(timeData(idx));
        
        % Plot Lidars firmly at relative ground level (0)
        set(lidar1Point, 'XData', lidar1_lon, 'YData', lidar1_lat, 'ZData', 0);
        set(lidar2Point, 'XData', lidar2_lon, 'YData', lidar2_lat, 'ZData', 0);
        
        % Calculate Lidar 2D directional line end points
        l1_lat_end = lidar1_lat + (scan_range * cosd(scan_azimuth)) / meters_per_lat_deg;
        l1_lon_end = lidar1_lon + (scan_range * sind(scan_azimuth)) / (meters_per_lat_deg * cosd(lidar1_lat));
        
        l2_lat_end = lidar2_lat + (scan_range * cosd(scan_azimuth)) / meters_per_lat_deg;
        l2_lon_end = lidar2_lon + (scan_range * sind(scan_azimuth)) / (meters_per_lat_deg * cosd(lidar2_lat));
        
        % Plot the directional lines flat at relative ground level (0)
        set(lidar1Line, 'XData', [lidar1_lon, l1_lon_end], 'YData', [lidar1_lat, l1_lat_end], 'ZData', [0, 0]);
        set(lidar2Line, 'XData', [lidar2_lon, l2_lon_end], 'YData', [lidar2_lat, l2_lat_end], 'ZData', [0, 0]);

        % Update the historical flight path using the relative altitude
        if idx > 1; set(pathLine, 'XData', lon(1:idx), 'YData', lat(1:idx), 'ZData', alt_relative(1:idx));
        else; set(pathLine, 'XData', NaN, 'YData', NaN, 'ZData', NaN); end
        
        set(currentPoint, 'XData', lon(idx), 'YData', lat(idx), 'ZData', alt_relative(idx));
        
        if needsLimitUpdate
            all_lons = [lon; lidar1_lon; lidar2_lon; l1_lon_end; l2_lon_end];
            all_lats = [lat; lidar1_lat; lidar2_lat; l1_lat_end; l2_lat_end];
            all_alts = [alt_relative; 0]; % Include 0 for the ground bounds
            
            padLon = max(0.0001, (max(all_lons) - min(all_lons)) * 0.1);
            padLat = max(0.0001, (max(all_lats) - min(all_lats)) * 0.1);
            padAlt = max(5, (max(all_alts) - min(all_alts)) * 0.1);
            
            xlim(ax, [min(all_lons)-padLon, max(all_lons)+padLon]);
            ylim(ax, [min(all_lats)-padLat, max(all_lats)+padLat]);
            zlim(ax, [min(all_alts)-padAlt, max(all_alts)+padAlt]);
            
            needsLimitUpdate = false; 
        end
    end
end