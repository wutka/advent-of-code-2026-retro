      PROGRAM MAIN(DAY1TX,OUTPUT,TAPE5=DAY1TX,TAPE6=OUTPUT) 
      INTEGER COUNTS(1000), IDS(1000), TEMP, NUMIDS
      INTEGER N, I, J
  
10    READ (5, 15,END=20) N
15    FORMAT(I3)
      COUNTS(N) = COUNTS(N) + 1
      IF (IDS(N) .EQ. 0) THEN 
        IDS(N) = N
        NUMIDS=NUMIDS+1
      END IF
      GO TO 10
  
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
      PRINT *, 'DAY1A = ', IDS(1) * IDS(2) * IDS(3)
      PRINT *, 'DAY1B = ', IDS(NUMIDS) * IDS(NUMIDS-1) * IDS(NUMIDS-2)
      END 
