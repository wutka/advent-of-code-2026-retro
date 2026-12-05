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
