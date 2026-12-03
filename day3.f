      PROGRAM MAIN(DAY3TX,OUTPUT,TAPE5=DAY3TX,TAPE6=OUTPUT) 
      CHARACTER*141 GRID(141) 
      INTEGER I, X1, Y1, X2, Y2, NUMPND, DIST, DX, DY
      INTEGER NUMSQA, NUMSQB
      INTEGER X(1500), Y(1500)
      READ (5,10) (GRID(I),I=1,141)
10    FORMAT (A141) 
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
      NUMSQA=0
      NUMSQB=0
      DO 100 I=1,NUMPND
        DIST=MIN(141-X(I),141-Y(I))
        DO 90 DX=1,DIST
          DO 80 DY=0,140
            X1=X(I) 
            Y1=Y(I) 
            X2=X(I)+DX
            Y2=Y(I)+DY
            IF (Y2 .GT. 141) GOTO 90
            IF (GRID(Y2)(X2:X2) .NE. '#') GOTO 80 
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
            NUMSQB=NUMSQB+1
            IF (DY .EQ. 0) THEN
              NUMSQA=NUMSQA+1 
            END IF
80        CONTINUE
90      CONTINUE
100   CONTINUE
      PRINT*, 'DAY3A=', NUMSQA
      PRINT*, 'DAY3B=', NUMSQB
      END 
