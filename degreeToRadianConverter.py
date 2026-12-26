import math

#function to convert degrees of longitutude/latitude into radians 
def degreeToRadianConverter(degree):
    radian = degree * (math.pi/180);
    return radian 


# Everything below here is hidden during an import
if __name__ == "__main__":

    #boolean variable to run while loop
    radiansNeeded = True 

    #while loop to handle multiple conversions
    while radiansNeeded:

        
        #Ask user for input
        degreeStr = input("Enter degrees to convert: ")
        #Convert String to float &  Print
        degree = float(degreeStr)
        
        #Run conversion 
        radian = degreeToRadianConverter(degree)
        print("Radians:", radian)

        continueConversion = input('Continue conversions?').strip().upper()
        if continueConversion != 'Y':
            print('Conversion completed.')
            break