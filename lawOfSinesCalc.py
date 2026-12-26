import math 
import degreeToRadianConverter

#Law of Sines Calculator 
#This program finds a missing side of a triangle prived one side is given, its respective opposite angle is given,
#and at least one other angle or side
isOn = True

while isOn:

#input
    sideB = float(input("Enter first side length: "))
    angleB = float(input("Enter first opposite angle: "))
    angleA = float(input("Enter second angle: "))


    #processing
    angleBRadians = degreeToRadianConverter.degreeToRadianConverter(angleB)
    angleARadians = degreeToRadianConverter.degreeToRadianConverter(angleA)
    sideA = sideB * (math.sin(angleARadians)/math.sin(angleBRadians))


    #output
    print(f"Your missing side length is {sideA} meters" );

    goAgain = input("Continue coversions?").strip().upper()
    if goAgain != 'Y':
        print('Conversions complete.')
        break
