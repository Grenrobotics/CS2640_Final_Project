# CS 2640 
# Name: Logan Quon, Brandon Yoon, Adrian Tapia Ceballos, Zakaria El-Assaad
# November 30, 2026
# here are the macros we are using

.macro getRandomInt(%lowerBound, %upperBound)
        li $v0, 42 # 42 calls for a random integer
        li $a0, 0
        li $a1, %upperBound
		sub $a1, $a1, %lowerBound
        syscall # result is stored in $a0
		add $a0, $a0, %lowerBound
.end_macro

.macro getCard()
        getRandomInt(0,51)

        # quotient is suit(0=H,1=D,2=C,3=S). Register LO
        # remainder is rank(0=Ace,1-9=2-10,10=J,11=Q,12=K). Register HI
        li $t0, 13

        # $a0 HOLDS the value of getRandomInt(0,52)
        div $a0, $t0
        mflo $t0
        mfhi $t1

        

        # $t1 = rank index (0-12)
        # $t3 = blackjack value
        #Checks for special cases such as
        #Face cards and aces
        beq $t1, 0, isAce
        bge $t1, 10, isFaceCard

        # Number cards (2-10)
        #adds 
        addi $t3, $t1, 1
        j cardValueDone

isAce:
	#ACES ARE SEEN AS 1 OR 11
	#THIS CODE SEES IT AS 11 NO MATTER WHAT!!
	#Adds 11 to $t3
        li $t3, 11
        j cardValueDone

isFaceCard:
        li $t3, 10

cardValueDone:
        # $t2 determines whose turn it is
        beq $t2, 1, addPlayer
        beq $t2, 2, addDealer
        j handValueDone

addPlayer:
        add $s3, $s3, $t3
        j handValueDone

addDealer:
        add $s4, $s4, $t3

handValueDone:
        # find address of suit string in array
        mul $t0, $t0, 4
        la $a0, suits
        add $t0, $a0, $t0
        lw $t0, 0($t0)

        # find address of rank string in array
        mul $t1, $t1, 4
        la $a0, ranks
        add $t1, $a0, $t1
        lw $t1, 0($t1)

        # print rank
        li $v0, 4
        move $a0, $t1
        syscall

	print(" of ")

        # print suit
        li $v0, 4
        move $a0, $t0
        syscall

	print("\n")

.end_macro

# prints string inputed as a parameter
.macro print(%str)
	.data
	str: .asciiz %str
	.text
	li $v0, 4
	la $a0, str
	syscall
.end_macro

.macro welcome()
	# prints welcomeMessage
	print("Hello and welcome to BLACKJACK! Step right up to take on the dealer and win some awesome prizes")
	
	# prints rules on how to play
	print("\n\nHOW TO PLAY")
	print("\n1. The objective of the game is to get a higher valued hand than the dealer BUT is less than or equal to 21.")
	print("\n2. You will wager a certain value before the game starts.")
	print("\n3. You will start with 2 cards visible to you. The dealer will have two cards but only one of them is visible to you.")
	print("\n4. You will have the option to 'hit' (draw a card) or 'stand' (STOP and end your turn).")
	print("\n5. Remember, be strategic. If your hand value is over 21, YOU LOSE the game and your wager.")
.end_macro 

.macro play()

	# Prompts user to type in 1 (yes) or no (2)
	# User will still be prompted until they type 1 or 2.
	print("\n\nWanna play some Blackjack 1(Yes) 2(No)?: ")
	
	# the value of 1 or 2 will be stored in $s0
	getUserInput()
	move $s0, $v0 

	print("\n")
.end_macro

.macro printBalance()
	print("\nBalance: $")
	
	# prints user balance stored in $s1
	li $v0, 1
	move $a0, $s1
	syscall
.end_macro 

.macro wagerPrompt()

	# prints user balance
	printBalance()
	
	print("\n\nHow much do you want to wager? NOTE: your wager must be at least $5 to PLAY but CANNOT be greater than your balance. ")
	
	# wagered value will be stored in $s2
	li $v0, 5
	syscall
	move $s2, $v0
	

.end_macro 

.macro printLowBalance()
	
	# prints user balance
	printBalance()
	
	print("\nYou don't have enough money to continue playing. Better luck next time!")

.end_macro

.macro hitOrStandPrompt()

	# prints prompt to either hit or stand
	print("Do you want to hit or stand?\nPlease type 1 for hit or 2 for stand: ")
	
	# store value into $s5
	getUserInput()
	move $s5, $v0
.end_macro

# gets user input and validates its a digit, then returns the digit in $v0. returns -1 in $v0 if not a digit
# only gets a single digit, not multiple digits such as 100 or 56.
.macro getUserInput()
.data
	buffer: .space 64

.text
	# get user input
	li $v0, 8
	la $a0, buffer
	li $a1, 64
	syscall

	# using a0 and a1 registers because temp and save registers are used for other things inside main file
	la $a0, buffer
	lb $a0, 0($a0) # load first byte
	
	# ascii codes for 0-9
	li $a1, 48
	li $a2, 57
	
	blt $a0, $a1, invalid
	bgt $a0, $a2, invalid

	sub $v0, $a0, $a1 #convert asciiz byte to int byte representation of int

	j finish

invalid:
	li $v0, -1 # first char not an int

finish:
.end_macro
