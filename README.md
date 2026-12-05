# Advent of Code 2026 - Adventures in Retrocomputing

I wasn't planning to do Advent of Code at all this year, but
I decided to see what it was like trying to solve the problems
on the kind of mainframe I used as a teen in the early 1980s.
I had an account on the Georgia Tech Cyber 74, thanks to
Dr. Ralph Buice of the Fernbank Science Center in Atlanta.
Later they upgraded to the Cyber 170 series, and then to 180.

I am using the Desktop Cyber system created by Tom Hunter,
via Kevin Jordan's fantastic packaging of various CDC operating
systems at: https://github.com/kej715/DtCyber

In this case, I am using the NOS 2.8.7 package.

I'm not sure how far I'll get before I hit memory and size limits.
I'm surprised I made it to day 3. Many times the AoC problems require
64-bit integers. The Cyber had 60-bit ints, although you could only
generally count on 48 bits in FORTRAN, but so far that hasn't been
an issue. The maximum memory available is usually either 131K or
262K 60-bit words. Unlike modern 64-bit systems where memory is
addressable at the byte level, you could only address the whole
60-bit word on the Cyber.

Another limitation on the Cyber is that it used a 64-bit character
set with no lowercase and missing some common characters like
the pipe and curly braces. They did have an ASCII mode that had
128 characters, which was a hack where a lowercase "a" was represented
by ^a. So I sometimes need to massage the data files a little, like
converting them to all uppercase. Sometimes I need to add a blank
line to the end as well.

When I use FORTRAN, it requires particular indentation and length
limits dictated by the earlier prevalence of punch cards. The first
5 characters in a line are reserved for numeric labels that are
optional. A non-digit in column 1 inducates a comment. A line can
be no longer than 72 characters (columns 73-80 can be used, but are
treated as comments). When a line would exceed 72 characters, you
can continue it on the next line by putting a character in column 6.
I use a C (since it is a continuation line), but + was also a popular
character.

Statements can't start before column 7, but you can indent them.
Spaces are completely ignored in FORTRAN, so `DO 10 I=1,5` means
the same thing as `DO10I=1,5`. There was a famous bug where someone
typed a "." instead of "," in a DO loop, so it was like `DO 10 I=1.5`
and instead of interpreting that as a loop, the compiler interpreted
it as assigning 1.5 to the variable `DO10I`.

## Day 1 - Three different implements in FORTRAN5
I started with FORTRAN5 (roughly Fortran 77), that was my main
language back in the day.
A typical approach to Day 1 might be to sort the counts and take
the top 3 and the bottom 3 (ignoring the 0's'), but there wasn't
a sort function in CDC FORTRAN, except for some calls to a file
sort/merge system. So, my first approach was to just read the file,
count the occurrences, and then manually compute the top and
bottom 3. One thing that you could do in CDC FORTRAN5 was to
specify a filename in the program statement, so to read the
data from DAY1TX (NOS didn't have file extensions, and had a
7 character limit on filenames), I can include the filename
in the PROGRAM statement:
```fortran
      PROGRAM MAIN(DAY1TX,OUTPUT,TAPE5=INPUT,TAPE6=OUTPUT)
```

Now I can read from tape 5 to read the file. In GNU Fortran,
you would instead do:
```fortran
      PROGRAM MAIN
...
      OPEN(UNIT=5,FILE='DAYTX',ACTION='READ')
```

So far, that is the only change I have had to make to any
of my CDC FORTRAN programs to get them to run under GNU
FORTRAN.

I read the file this way:
```fortran
10    READ (5, 15,END=20) N
15    FORMAT(I3)
      COUNTS(N) = COUNTS(N) + 1
      LINES = LINES + 1
      GO TO 10
```

The 15 in the READ statement tells it to use the format specified at label 15.
FORTRAN has some pretty nice file reading features, I'll show one for day 3 below.
The `END=20` means it should jump to label 20 when it hits the end of file.

I have three versions of Day 1 in FORTRAN. One that doesn't sort, one that
does a bubble sort, and one that sorts using a binary heap.

### `day1_nosort.f` - No Sorting
Next, instead of sorting, I just loop through all the counts and track the
top 3 with 3 separate variables. I do the same for the least 3, with the caveat
that I have to make sure I ignore counts of 0. Here is how I track the best 3:
```fortran
20    DO 30 I=1, 1000
      IF (COUNTS(N) .GE. BESTC1) THEN
        BESTC3 = BESTC2
        BESTC2 = BESTC1
        BESTC1 = COUNTS(I)
        BESTN3 = BESTN2
        BESTN2 = BESTN1
        BESTN1 = I
      ELSE IF (COUNTS(I) .GE. BESTC2) THEN
        BESTC3 = BESTC2
        BESTC2 = COUNTS(I)
        BESTN3 = BESTN2
        BESTN2 = I
      ELSE IF (COUNTS(I) .GE. BESTC3) THEN
        BESTC3 = COUNTS(I)
        BESTN3 = I
      END IF
```

Then to print the answer I just do:
```fortran
      PRINT *, 'DAY1A = ', BESTN3 * BESTN2 * BESTN1
```

The sequence for computing the least is similar.

### `day1.f` - Bubble Sort
Next, I tried sorting the counts using a bubble sort, while sorting an array of
IDS in parallel to keep track of which count belongs to which ID:
```fortran
20    DO 40 I=1, 999
        DO 30 J=I+1, 1000
          IF (COUNTS(I) .LT. COUNTS(J)) THEN
            TEMP=COUNTS(I)
            COUNTS(I)=COUNTS(J)
            COUNTS(J)=TEMP
            TEMP=IDS(I)
            IDS(I)=IDS(J)
            IDS(J)=TEMP
          END IF
30      CONTINUE
40    CONTINUE
```

This is actually a bad way to do it because I lose the ability to look up counts
by ID, but I don't actually need to. It would have been slightly more efficient to
only sort IDS by doing this:
```fortran
20    DO 40 I=1, 999
        DO 30 J=I+1, 1000
          IF (COUNTS(IDS(I)) .LT. COUNTS(IDS(J))) THEN
            TEMP=IDS(I)
            IDS(I)=IDS(J)
            IDS(J)=TEMP
          END IF
30      CONTINUE
40    CONTINUE
```

This way, COUNTS(1) always has the count for ID 1, but the
IDS are ordered from most frequent to least. When initially doing the
counts, I also counted how many IDS there are, so when I go to print
the result for part 2, I get the last three non-zero IDS:
```fortran
      PRINT *, 'DAY1B = ', IDS(NUMIDS) * IDS(NUMIDS-1) * IDS(NUMIDS-2)
```

### `day1bh` - Sorting with a binary heap
Bubble sort is easy to code, but for N items it takes roughly N^2
operations to do the sort. For a small N that's fine, but for N=1000
you are getting to around 1 million operations. The Quicksort algorithm
is popular and easy to code, but may be a little more complicated in
FORTRAN5 where recursion wasn't available. A binary heap is a good alternative
that has similar performance and is easy to implement. I won't go into
the details here, but look at `BHPUSH` and `BHPOP` in `day1bh.f` to see it.
You'll see that what I am putting on the heap is actually arrays of size 2,
where the first element is the count for an ID and the second is the ID.
The heap is coded to always return the lowest value (modern implementations
let you choose), but for this, I just pass the negative count when I am
counting the most frequent, so that the most frequent is at the top of
the heap.

So, first I loop through the counts and push them onto their heaps (notice
that I skip the counts that are 0):
```fortran
20    DO 25 I=1, 1000
        IF (COUNTS(I) .GT. 0) THEN
          VAL(1)=-COUNTS(I)
          VAL(2)=I
          CALL BHPUSH(VAL, HLEN1, HEAP1)
          VAL(1)=COUNTS(I)
          CALL BHPUSH(VAL, HLEN2, HEAP2)
        END IF
25    CONTINUE
```

I want to point out here that FORTRAN subroutines can modify
parameter values, `HLEN1` and `HLEN2` are incremented by `BHPUSH`.

Then I loop, pulling three elements off each heap and multiplying them
together:
```fortran
      DAY1A=1
      DAY1B=1
      DO 30 I=1,3
        CALL BHPOP(HLEN1, HEAP1, VAL)
        DAY1A=DAY1A*VAL(2)
        CALL BHPOP(HLEN2, HEAP2, VAL)
        DAY1B=DAY1B*VAL(2)
30    CONTINUE
      PRINT *, 'DAY1A = ', DAY1A
      PRINT *, 'DAY1B = ', DAY1B
```

## Day 2 - BASIC (`day2.bas`)
Basic was my first programming language, so I thought it would be
fun to try that for Day 2. If your first look at basic was 
Visual Basic, you may not know that earlier BASIC programs had line
numbers for every line. I found it refreshing to work again with
BASIC this way, inserting lines just by adding a line with a number
between the two I was inserting between (e.g. 145 to insert between 140
and 150). On CDC BASIC, the `RESEQ` command would renumber the program.

I was surprised just how short my BASIC program was to solve this day.
I read the file in as a string:
```basic
00100 FILE #1="DAY2TX"
00110 READ #1,P$
00120 CLOSE #1
```
I set up some variables, and create an array of size 6 for the count of
each letter:
```basic
00130 L=LEN(P$)
00140 P=0
00150 D=0
00160 DIM C(6)
```

Then I loop through the string, converting each letter to a number `P1` between
0 and 5. I Increment the count for that letter, and then I compute the
distance `D0` from the current position `P` to the next occurrence of the letter
with number `P1`. Then I change the current position to P1, and add `D0` to
the total distance `D`:
```basic
00170 FOR I=1 TO L
00180 P1=POS("ROYGBV",P$(I:I))-1
00190 C(P1+1)=C(P1+1)+1
00200 IF P1 > P THEN LET D0=P1-P ELSE LET D0=(P1+6)-P
00210 P=P1
00220 D=D+D0
00230 NEXT I
00240 PRINT "DAY2A=",D
```

So far, you have seen the entire program to compute part 1. To compute part 2,
the trick is that you want to stay on the same letter as long as possible, and
each time you stay on a letter its distance is 6. So, since you start with `R`,
you stay there for as many R's as are in your program, so the initial distance
is 6 * the number of R's:
```basic
00250 D=C(1)*6
```
After that, you want to pick the letter farthest away from the current one
in the string ROYGBV. That means, the one to the left of it (wrapping around
to V from R). If all the letters occur in your program, that means you'd
have to travel a distance of 5 when changing letters, but since some may not
occur, that distance will drop. So, we start with an initial distance `D0` of 5:
```basic
00260 D0=5
```

Then we loop from V (6) down to G (2). If any letter has a count of 0,
we just decrement the distance by one, and go to the next letter. Otherwise,
if a letter has a count > 0, we add the initial distance `D0` to the
total distance `D`, representing the distance from the previous letter to
this one, and then add in 6 times the letter count minus one. The minus
one is because the distance to the first occurrence of that letter was
`D0`, and then the distance to the rest is 6. Here is the rest of the program, 25
lines in all:
```basic
00270 FOR P1=6 TO 2 STEP -1
00280 IF C(P1)=0 THEN 00320
00290 D=D+D0+6*(C(P1)-1)
00300 D0=5
00310 GOTO 00330
00320 D0=D0-1
00330 NEXT P1
00340 PRINT "DAY2B=",D
```

## Day 3 (`day3.f`)
I was figuring that I would be done with this the first time I hit one of
those grid problems, but this one was still doable. I store the grid as
an array of strings. On the Cyber, this is particularly important. Because
the Cyber has 60-bit words, and a 6-bit character set, it packs 10 characters
into every word of memory. If I made a 141 by 141 array in Fortran with any
data type, it would take up about 10 times as much memory as having an array of
141 character strings of length 141.

I mentioned earlier that FORTRAN has some nice facilities for file reading.
In this case, I can tell it to read all 141 rows at once:
```fortran
      READ (5,10) (GRID(I),I=1,141)
10    FORMAT (A141) 
```

I also make arrays to hold the X and Y coordinates at each `#` symbol, so
I don't have to loop through all the empty space:
```fortran
      NUMPND=0
      DO 30 Y1=1,141
      DO 20 X1=1,141
      IF (GRID(Y1)(X1:X1) .EQ. '#') THEN
        NUMPND=NUMPND+1
        X(NUMPND)=X1
        Y(NUMPND)=Y1
      END IF
20    CONTINUE
30    CONTINUE
```

Now, I loop through all the locations with a `#`:
```fortran
      NUMSQA=0
      NUMSQB=0
      DO 100 I=1,NUMPND
```

I compute the maximum distance I can travel in the X direction by
looking at how far to the right and down I could travel:
```fortran
        DIST=MIN(141-X(I),141-Y(I))
        DO 90 DX=1,DIST
```

Now, for part 2, I have to consider rotations, so I also may need to
travel in the positive Y direction. Part 1 is just the case where you
travel 0 positions in the Y direction. Rather than calculate the maximum
Y to try, I loop to the max, but quit if any coordinates are out of bounds:
```fortran
          DO 80 DY=0,140
            X1=X(I) 
            Y1=Y(I) 
            X2=X(I)+DX
            Y2=Y(I)+DY
            IF (Y2 .GT. 141) GOTO 90
```

So, assuming that `X2` and `Y2` are not out of bounds, if there isn't a `#`
at that location, this combination of `DX` and `DY` doesn't produce a square,
so go to the next DY (`GOTO 80` here is like doing a `continue` in other languages):
```fortran
            IF (GRID(Y2)(X2:X2) .NE. '#') GOTO 80 
```

Now I just rotate around to the other coordinates, adding or subtracting `DX` and
`DY` as is appropriate, and making sure a `#` appears:
```fortran
            X2=X2-DY
            Y2=Y2+DX
            IF ((X2 .LT. 1) .OR. (X2 .GT. 141)) GOTO 80
            IF ((Y2 .LT. 1) .OR. (Y2 .GT. 141)) GOTO 80
            IF (GRID(Y2)(X2:X2) .NE. '#') GOTO 80 
            X2=X2-DX
            Y2=Y2-DY
            IF ((X2 .LT. 1) .OR. (X2 .GT. 141)) GOTO 80
            IF ((Y2 .LT. 1) .OR. (Y2 .GT. 141)) GOTO 80
            IF (GRID(Y2)(X2:X2) .NE. '#') GOTO 80 
```

At this point, there is a square, so increment the count for part 2, and
if `DY` is 0, increment the count for part 1:
```fortran
            NUMSQB=NUMSQB+1
            IF (DY .EQ. 0) THEN
              NUMSQA=NUMSQA+1 
            END IF
```

Here's the rest:
```fortran
80        CONTINUE
90      CONTINUE
100   CONTINUE
      PRINT*, 'DAY3A=', NUMSQA
      PRINT*, 'DAY3B=', NUMSQB
      END 
```

## Day4 `day4.bas` and `day4.f`

### `day4.bas` - Very Slow
This one is doable in BASIC, but it hits the default time limit. I did
`SETTL,200` and it was fine, I think it takes about 2.5 minutes
to run. I have nested GOSUBs here, definitely getting into the
spaghetti code arena. The first part is typical, reading the
file, but I am also building up the `B$` variable that is the
concatenation of all the barcodes. 
```basic
00100 S=0
00110 B$=""
00120 FILE #1="DAY4TX"
00130 IF END #1 THEN 00250
00140 INPUT #1,L$
00150 B$=B$+L$
00160 GOSUB 00180
00170 GOTO 00130
```

Next we have the routine that tries all key lengths starting
at 1:
```basic
00180 LET L=LEN(L$)
00190 FOR N=1 TO L
00200 GOSUB 00310
00210 IF Y=1 THEN 00230
00220 NEXT N
00230 S=S+N
00240 RETURN
```

When we finish reading the file, we jump down to 00250,
which prints the result for the first part, closes the
file, and then sets `L$=B$` and calls back to 00180 to
find the length for the concatenation of all the codes:
```basic
00250 PRINT "DAY4A=",S
00260 CLOSE #1
00270 L$=B$
00280 GOSUB 00180
00290 PRINT "DAY4B=",N
00300 GOTO 00430
```

Finally, we have the routine that verifies whether a particular
key length works. It iterates from 1 to `N` where `N` is the
proposed code length. It takes the character in the string at
that position and assigns it to `C$`. Then, it loops through
all the other characters in the string that need to match
that position (`FOR J=I+N to L STEP N`). If neither the
current place in the string nor `C$` are "?", and
they do not match, then the code length fails and we immediately
exit both loops. Otherwise, if `C$` is a "?" but the current
place is not, that means that `C$` should take on the value
at the current place and remain that way for the rest of
the steps. If it encounters a non-? that isn't the same,
then this code length won't work:
```basic
00310 P=1
00320 FOR I=1 TO N
00330 C$=L$(I:I)
00340 FOR J=I+N TO L STEP N
00350 IF L$(J:J) <> "?" AND C$ <> "?" AND L$(J:J) <> C$ THEN 00410
00360 IF C$="?" AND L$(J:J)<>"?" THEN C$=L$(J:J)
00370 NEXT J
00380 NEXT I
00390 Y=1
00400 GOTO 00420
00410 Y=0
00420 RETURN
00430 END
```

### `day4.ftn` - Much faster, better structure
If I had to guess why the BASIC version is slow it is
that it doesn't have any type declarations, so it probably
has to do more type checking on-the-fly. Maybe its string
handling is also slower. Besides the speedup, the FORTRAN
version is preferable because I am able to structure the
code with actual functions instead of those GOSUBs in BASIC.
Otherwise, the logic is the same. Where in BASIC I kept appending
the current line to the big `B$` string, in FORTRAN I just insert
the characters at the appropriate place in the big string.
```fortran
      PROGRAM MAIN(DAY4TX,OUTPUT,TAPE5=DAY4TX,TAPE6=OUTPUT) 
      CHARACTER BARCODE*8, BIGCODE*20000
      INTEGER L, SUM, RPT, POS
      INTEGER I
      POS=0
10    READ (5,20,END=100) BARCODE
20    FORMAT(A8)
      L=TRIMLEN(BARCODE)
      BIGCODE(POS+1:POS+L)=BARCODE(1:L) 
      POS=POS+L
      RPT=CALCRPT(BARCODE,L)
      SUM=SUM+RPT
      GOTO 10
100   PRINT*, 'DAY4A=', SUM
      RPT=CALCRPT(BIGCODE,POS)
110   PRINT*, 'DAY4B=', RPT
      END 
```

CDC Fortran doesn't seem to have a library of string manipulation
routines, so I wrote one to get the length of the string minus the
spaces of padding that were added in reading:
```fortran
      FUNCTION TRIMLEN(STR)
      CHARACTER STR*8
      INTEGER I
      TRIMLEN=8
      DO 10 I=1,8
        IF (STR(I:I) .EQ. ' ') THEN
          TRIMLEN=I-1
          GOTO 20
        END IF
10    CONTINUE
20    RETURN
      END 
```

To calculate the length of the part that can repeat, I just
try each length from 1 to the string length until the `REPEATS`
function returns true for one of them:
```fortran
      FUNCTION CALCRPT(CODE, CODELEN)
      CHARACTER CODE*(*)
      INTEGER CODELEN, RPT
      LOGICAL REPEATS
      CALCRPT=-1
      DO 10 RPT=1,CODELEN
        IF (REPEATS(CODE, CODELEN, RPT)) THEN
          CALCRPT=RPT
          GOTO 20
        END IF
10    CONTINUE
20    RETURN
      END 
```

Finally, the `REPEATS` function does what the BASIC one does.
To test whether the first `RPTLEN` letters in the code can
be repeated to generate the whole code, we loop through each
of those letters. Then, for each letter, we look at the places
that occur in multiples of `RPTLEN` away from that char. If
the original char is a '?', we hold onto that until we see a
non-? in any of the repeating positions, and when we do, we
set `CH` to that character, and then verify that the remaining
repeating positions have that same character.
```fortran
      LOGICAL FUNCTION REPEATS(CODE, CODELEN, RPTLEN)
      CHARACTER CODE*(*), CH*1
      INTEGER CODELEN, RPTLEN, I, J
      REPEATS = .TRUE.
      DO 20 I=1,RPTLEN
        CH=CODE(I:I)
        DO 10 J=I+RPTLEN,CODELEN,RPTLEN 
          IF ((CODE(J:J) .NE. '?') .AND.
     +        (CH .NE. '?') .AND. (CODE(J:J) .NE. CH)) THEN 
            REPEATS = .FALSE. 
            GOTO 30 
          END IF
          IF ((CODE(J:J) .NE. '?') .AND. (CH .EQ. '?')) THEN
            CH = CODE(J:J)
          END IF
10      CONTINUE
20    CONTINUE
30    RETURN
      END 
```

# Day 5 `day5.f`
I made one concession today, which is that rather than writing a
parser for the test input, I translated it by hand into numeric
inputs.

To do the first part, I have three nested loops that try all the
digits for each value. I use an array of boolean (logical) values
to determine whether I have seen that number any more. For part 1,
it only needs to be of size 1000, but for part 2 it is 10000.

I have a function called `APPLY` that applies a particular operation
to a value. Most of the operations are straightforward. Maybe the
one unusual one is replacing a digit (`OP`=4). There's no need to do a string
conversion, I just loop through the digits from right to left and
do the replacement when necessary, building up a new value (`NEWVAL`).
```fortran
      INTEGER FUNCTION APPLY(D,OP,PARAM1,PARAM2)
      INTEGER DISP,OP,PARAM1,PARAM2,NEWVAL,DIGITS,I,DIGIT,MULT,D
      DISP=D
      IF (OP .EQ. 1) THEN
        APPLY=DISP*10+PARAM1
      ELSE IF (OP .EQ. 2) THEN
        APPLY=DISP*PARAM1
      ELSE IF (OP .EQ. 3) THEN
        APPLY=DISP/PARAM1
      ELSE IF (OP .EQ. 4) THEN
        NEWVAL=0
        MULT=1
10      DIGIT=MOD(DISP,10)
        IF (DIGIT .EQ. PARAM1) THEN
          DIGIT=PARAM2
        END IF
        NEWVAL=NEWVAL+DIGIT*MULT
        IF (DISP .GE. 10) THEN
          MULT=MULT*10
          DISP=DISP/10
          GOTO 10
        END IF
        APPLY=NEWVAL
      ELSE IF (OP .EQ. 5) THEN
        NEWVAL=0
        MULT=1
20      IF (DISP .GT. 0) THEN 
          NEWVAL = NEWVAL + MOD(DISP, 8) * MULT
          MULT=MULT*10
          DISP=DISP/8
          GOTO 20
        END IF
        APPLY=NEWVAL
      ELSE IF (OP .EQ. 6) THEN
        APPLY=DISP/10
      END IF
      RETURN
      END 
```

With that function written, I just read in the button definitions from
a file with nine lines, where each line has a number for the operation,
the first argument (or 0 if it has no args) and the second argument
(again 0 if not used). Then I have the nested loops, marking off
the numbers I find. I also add the found numbers to a work queue
that is used for part 2:
```fortran
      PROGRAM MAIN(DAY5TX,OUTPUT,TAPE5=DAY5TX,TAPE6=OUTPUT) 
      INTEGER BTYPE(9), BPARAM1(9), BPARAM2(9)
      INTEGER I, J, K, DISP, SUM, APPLY, DISPJ, DISPK
      INTEGER QUEUE(10000),QIN,QOUT
      LOGICAL USED(10000)
      CHARACTER LINE*80
  
      READ (5,10) (BTYPE(I),BPARAM1(I),BPARAM2(I),I=1,9)
10    FORMAT(I1,1X,I1,1X,I1)
      QIN=1
      DO 40 I=1, 9
        DISP=0
        DISP=APPLY(DISP, BTYPE(I), BPARAM1(I), BPARAM2(I))
        IF (.NOT. USED(DISP+1)) THEN
          SUM=SUM+DISP
          USED(DISP+1) = .TRUE.
          QUEUE(QIN)=DISP
          QIN=QIN+1 
        END IF
        DO 30 J=1,9 
          DISPJ=DISP
          DISPJ=APPLY(DISPJ, BTYPE(J), BPARAM1(J), BPARAM2(J))
          IF (.NOT. USED(DISPJ+1)) THEN 
            SUM=SUM+DISPJ
            USED(DISPJ+1) = .TRUE.
            QUEUE(QIN)=DISPJ
            QIN=QIN+1
          END IF
          DO 20 K=1,9
            DISPK=DISPJ
            DISPK=APPLY(DISPK, BTYPE(K), BPARAM1(K), BPARAM2(K))
            IF (.NOT. USED(DISPK+1)) THEN
              SUM=SUM+DISPK
              USED(DISPK+1)=.TRUE.
              QUEUE(QIN)=DISPK
              QIN=QIN+1
            END IF
20        CONTINUE
30      CONTINUE
40    CONTINUE
      PRINT*, 'DAY5A=',SUM
```

At this point, I have printed the result for the first part,
and the `QUEUE` array has `QIN`-1 numbers, which are the ones already
found. Now I start at the beginning of the queue, pull off that number,
try each of the nine buttons on it, and if it generates a new number,
I add it to the sum, and also append it to the queue. The `QOUT` variable
tracks where I am in consuming the queue. Eventually, `QOUT` catches
up with `QIN` and when they are equal, the queue is empty and we are done:
```fortran
      QOUT=1
50    DISP=QUEUE(QOUT)
      QOUT=QOUT+1
      DO 60 I=1,9
        DISPJ=APPLY(DISP, BTYPE(I), BPARAM1(I), BPARAM2(I)) 
        IF (DISPJ .GE. 10000) GOTO 60
        IF (.NOT. USED(DISPJ+1)) THEN
          SUM=SUM+DISPJ
          USED(DISPJ+1)=.TRUE.
          QUEUE(QIN)= DISPJ
          QIN=QIN+1 
        END IF
60    CONTINUE
      IF (QOUT .LT. QIN) GOTO 50
      PRINT*, 'DAY5B=',SUM
      END 
```

