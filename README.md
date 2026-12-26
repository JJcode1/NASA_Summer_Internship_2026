## NASA Summer Internship 2026

The following files were all scripts I created, some portions using NASA's proprietary generative AI, during my 10 week summer 2026 research internship at NASA Langley Research Center in Hampton, Virginia. The focus of my research project was to characterize the rate of decay of the wake vortex of a proprietary eVTOL aircraft for the consideration of its' commercial viability in dense urban environments.

- Flight_path_tracker: MATLAB based 3D Flight Path Visualizer that uses proprietary telemetry data to display the flight path of an eVTOL in relation to two LIDARS performing an RHI scan directly in the path of the eVTOL.

- Elevation_against_distance: MATLAB based script that is capable of parsing millions of lines of processed RHI scan and displaying a scatter plot(or line graph) depicting the elevation angle of the scan at a given distance. This particular script was used to identify the distance, angle, and ultimately the height of the wake vortex produced by th eVTOL over a given time frame

- lawOfSinesCalc.py: This program finds the length of a missing side of a triangle provided one side is given, its respective opposite angle is given,
#and at least one other angle or side

- distanceCalc.py: This program runs an Equirectangular distance approximation equation on two entered longitudes and latitudes to determine the distance between two objects with known latitudes and longitudes

- degreeToRadianConverter.py: This program converts degrees of longitude/latitude into radians 
