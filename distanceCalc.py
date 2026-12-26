import math
#This program runs an Equirectangular distance approximation equation based on two entered longitudes and latitudes, respectively 

#input
R = 6371000
lidarOneLatInRadians = 0.6105923609163415
lidarOneLongInRadians = -2.057098596774185

while True: #while loop to run multiple analyses
    #Latitude inputs 
    #latOneStr = input('Enter 1st latitude in radians: ')
    #latTwoStr = input('Enter 2nd latitude in radians: ')

    latTwoStr = input('Enter new object latitude in radians: ')
    #Latitude string conversion to float
    #latOne = float(latOneStr)
    latOne = lidarOneLatInRadians
    latTwo = float(latTwoStr)
    
    #Longitude inputs
    #longOneStr = input('Enter 1st longitude in radians: ')
    #longTwoStr = input('Enter 2nd longitude in radians: ')
    longTwoStr = input('Enter new object longitude in radians: ')

    #Longitude string conversion to float 
    #longOne = float(longOneStr)
    longOne = lidarOneLongInRadians
    longTwo = float(longTwoStr)

    #process

    #solving for x based on inputs
    x = (longTwo - longOne) * math.cos((latOne + latTwo)/2)

    #solving for y based on inputs
    y = latTwo - latOne

    # function for calculating distance in meters
    def distanceCalc(x, y):
        distance = R * (math.sqrt(math.pow(x, 2) + math.pow(y, 2)))
        return distance 

    distanceOutput = distanceCalc(x,y)

    #output
    print('Distance: ', distanceOutput, ' meters')
    continueOn = input("Would you like to convert another distance? (Y/N)").strip().upper()
    if continueOn != 'Y':
        print('Conversions complete.')
        break
