.586
.MODEL FLAT, C

;************************************ SOLUCIÓ BASE *****************************************************

; Funcions definides en C
printChar_C PROTO C, value:SDWORD
gotoxy_C    PROTO C, value:SDWORD, value1:SDWORD
getch_C     PROTO C

; Subrutines cridades des de C
public C showCursor, showPlayer, showBoard, moveCursor, moveCursorContinuous, putPiece, CheckAround, CheckLineHVF

; Variables utilitzades - declarades en C
extern C row: DWORD, col: DWORD, rowScreen: DWORD, colScreen: DWORD, rowScreenIni: DWORD, colScreenIni: DWORD
extern C carac: BYTE, tecla: BYTE, colCursor: DWORD, rowCursor: DWORD, player: DWORD, mBoard: BYTE, pos: DWORD, neighbors: DWORD
extern C insert: DWORD, Winner: DWORD

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Descripció de les variables
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; carac:        Variable on s'emmagatzema el caràcter a imprimir per pantalla
; tecla:        Variable on s'emmagatzema el caràcter llegit del teclat
; player:       Variable que indica el jugador al que correspon el torn
; mBoard:       Matriu de 10x10 enters que conté l'estat del tauler de joc
; pos:          Índex per a accedir a la matriu mBoard (calculat per calcIndex)
; neighbors:    Indica el nombre de veïns de la casella on està el cursor
; row:          Valor numèric de la fila on estem realitzant la jugada (0-9)
; col:          Valor numèric de la columna on estem realitzant la jugada (0-9)
; rowCursor:    Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor:    Valor numèric de la columna on volem posar el cursor (0-9)
; rowScreen:    Fila on volem posicionar el cursor a la pantalla
; colScreen:    Columna on volem posicionar el cursor a la pantalla
; rowScreenIni: Fila de la primera posició de la matriu a la pantalla
; colScreenIni: Columna de la primera posició de la matriu a la pantalla
; insert:       Indica si s'ha produït una inserció de fitxa al tauler
; Winner:       0: Encara no hi ha guanyador, 1: guanya player 1, 2: guanya player 2, 3: empat
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subrutines implementades:
; showCursor, showPlayer, showBoard, moveCursor, moveCursorContinuous, calcIndex, CheckAround, putPiece, CheckLineHVF
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.code

;; Macros que guarden i recuperen de la pila els registres de propòsit general (arquitectura x86 de 32 bits)
Push_all macro
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
endm

Pop_all macro
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
endm


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Situar el cursor en una fila i una columna de la pantalla
; en funció de la fila i columna indicats per les variables colScreen i rowScreen
; cridant a la funció gotoxy_C.
;
; Ús de la funció:
;   mov [rowScreen], eax  ; carrega el valor de eax a la variable "rowScreen"
;   mov [colScreen], ebx  ; carrega el valor de ebx a la variable "colScreen"
;   call gotoxy           ; posiciona el cursor a les coordenades (rowScreen, colScreen) de pantalla
;
; Variables utilitzades:
; rowScreen: Fila on volem posicionar el cursor a la pantalla.
; colScreen: Columna on volem posicionar el cursor a la pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
gotoxy proc
    push ebp
    mov  ebp, esp
    Push_all

    ; Quan cridem la funció gotoxy_C(int row_num, int col_num) des d'assemblador
    ; els paràmetres s'han de passar per la pila
    mov eax, [colScreen]
    push eax
    mov eax, [rowScreen]
    push eax
    call gotoxy_C
    pop eax
    pop eax

    Pop_all

    mov esp, ebp
    pop ebp
    ret
gotoxy endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Mostrar un caràcter, guardat a la variable carac
; en la pantalla en la posició on està el cursor,
; cridant a la funció printChar_C.
;
; Ús de la funció:
;   mov [carac], al  ; guarda el valor del registre al a la variable "carac"
;   call printch     ; imprimeix el caràcter "carac" a la pantalla a la posició actual del cursor
;
; Variables utilitzades:
; carac: Variable on s'emmagatzema el caràcter a imprimir per pantalla.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
printch proc
    push ebp
    mov  ebp, esp
    ; Guardem l'estat dels registres del processador perquè
    ; les funcions de C no mantenen l'estat dels registres.
    Push_all

    ; Quan cridem la funció printChar_C(char c) des d'assemblador,
    ; el paràmetre (carac) s'ha de passar per la pila.
    xor eax, eax
    mov al, [carac]
    push eax
    call printChar_C

    pop eax
    Pop_all

    mov esp, ebp
    pop ebp
    ret
printch endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; ATENCIÓ: NO PODEU MODIFICAR AQUESTA RUTINA.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Llegir un caràcter de teclat
; cridant a la funció getch_C
; i deixar-lo a la variable tecla.
;
; Ús de la funció:
;   call getch        ; captura un caràcter de teclat i el guarda a la variable "tecla"
;   mov al, [tecla]   ; porta el valor de la variable tecla al registre al
;
; Variables utilitzades:
; tecla: Variable on s'emmagatzema el caràcter llegit del teclat.
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
getch proc
    push ebp
    mov  ebp, esp

    Push_all

    call getch_C
    mov [tecla], al

    Pop_all

    mov esp, ebp
    pop ebp
    ret
getch endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Posicionar el cursor a la columna indicada per les variables rowCursor i colCursor.
; Converteix les coordenades del joc (0-9) a coordenades de pantalla (rowScreen, colScreen):
;
;            rowScreen = rowScreenIni + (rowCursor * 2)
;            colScreen = colScreenIni + (colCursor * 4)
;
; Variables utilitzades:
; rowCursor:    Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor:    Valor numèric de la columna on volem posar el cursor (0-9)
; rowScreen:    Fila on volem posicionar el cursor a la pantalla
; colScreen:    Columna on volem posicionar el cursor a la pantalla
; rowScreenIni: Fila de la primera posició de la matriu a la pantalla
; colScreenIni: Columna de la primera posició de la matriu a la pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showCursor proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    ; Guardem els registres que modificarem i que no són volàtils
    push eax
    push ebx

    ; Calcular rowScreen = rowScreenIni + (rowCursor * 2)
    mov eax, [rowCursor]    ; eax = rowCursor
    shl eax, 1              ; eax = rowCursor * 2 (shl 1 és més eficient que mul 2)
    mov ebx, [rowScreenIni] ; ebx = rowScreenIni
    add eax, ebx            ; eax = rowScreenIni + (rowCursor * 2)
    mov [rowScreen], eax    ; Guardem el resultat a la variable rowScreen

    ; Calcular colScreen = colScreenIni + (colCursor * 4)
    mov eax, [colCursor]    ; eax = colCursor
    shl eax, 2              ; eax = colCursor * 4 (shl 2 és més eficient que mul 4)
    mov ebx, [colScreenIni] ; ebx = colScreenIni
    add eax, ebx            ; eax = colScreenIni + (colCursor * 4)
    mov [colScreen], eax    ; Guardem el resultat a la variable colScreen

    ; Cridem a la subrutina per posicionar el cursor
    call gotoxy

    ; Restaurem els registres
    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
showCursor endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Calcula l'índex per a accedir a la matriu mBoard en assemblador.
; mBoard[row][col] en C correspon a [mBoard + pos] en assemblador.
;
;            pos = (row * 10 + col) * TamanyDeDadaEnBytes
;
; En el nostre cas TamanyDeDadaEnBytes és 1 perquè mBoard és una matriu de bytes.
;
; Variables utilitzades:
; row: Valor numèric de la fila on estem realitzant la jugada (0-9)
; col: Valor numèric de la columna on estem realitzant la jugada (0-9)
; pos: Índex per a accedir a la matriu mBoard (resultat de calcIndex)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
calcIndex proc
    push ebp
    mov  ebp, esp
    ; Inici codi de la pràctica

    push eax
    push ebx

    mov eax, [row]
    mov ebx, eax
    shl eax, 3              ; eax = row * 8
    shl ebx, 1              ; ebx = row * 2
    add eax, ebx            ; eax = row * 10
    pop ebx

    add eax, [col]          ; eax = row * 10 + col
    mov [pos], eax

    pop eax

    ; Fi codi de la pràctica
    mov esp, ebp
    pop ebp
    ret
calcIndex endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Escriu el valor de cada casella emmagatzemat a mBoard en la posició corresponent de pantalla.
; Va movent el cursor a cada posició del tauler cridant showCursor i mostra el caràcter amb printch.
;
; Variables utilitzades:
; carac:     Variable on s'emmagatzema el caràcter a imprimir per pantalla
; mBoard:    Matriu de 10x10 bytes que conté l'estat del tauler de joc
; pos:       Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; row:       Valor numèric de la fila actual (0-9)
; col:       Valor numèric de la columna actual (0-9)
; rowCursor: Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor: Valor numèric de la columna on volem posar el cursor (0-9)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showBoard proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; Bucle extern per a les files (row)
    mov ecx, 0              ; ecx serà el nostre comptador de files (row = 0)
Fila_Loop:
    cmp ecx, 10             ; Comprovem si row < 10
    jge Fi_Fila_Loop        ; Si row >= 10, sortim del bucle de files

    ; Bucle intern per a les columnes (col)
    mov edx, 0              ; edx serà el nostre comptador de columnes (col = 0)
Col_Loop:
    cmp edx, 10             ; Comprovem si col < 10
    jge Fi_Col_Loop         ; Si col >= 10, sortim del bucle de columnes

    ; Posicionem el cursor a la pantalla
    mov [rowCursor], ecx    ; rowCursor = comptador de fila (ecx)
    mov [colCursor], edx    ; colCursor = comptador de columna (edx)
    call showCursor

    ; Obtenim el caràcter del tauler (mBoard)
    mov [row], ecx          ; row = comptador de fila (ecx)
    mov [col], edx          ; col = comptador de columna (edx)
    call calcIndex          ; Calcula 'pos' basant-se en 'row' i 'col'

    mov esi, [pos]          ; esi = pos (índex calculat)
    lea ebx, [mBoard]       ; ebx = adreça base de mBoard
    mov al, [ebx + esi]     ; al = mBoard[pos] (el caràcter)

    ; Imprimim el caràcter
    mov [carac], al         ; Guardem el caràcter a la variable 'carac'
    call printch            ; Imprimim el caràcter

    ; Continuem bucle intern (columnes)
    inc edx                 ; col++
    jmp Col_Loop

Fi_Col_Loop:
    ; Continuem bucle extern (files)
    inc ecx                 ; row++
    jmp Fila_Loop

Fi_Fila_Loop:
    ; Restaurem els registres
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
showBoard endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subrutina que implementa el moviment del cursor: 'i' amunt, 'k' avall, 'j' esquerra, 'l' dreta.
; Accepta les tecles ('i', 'j', 'k', 'l', 'q', ' ') i valida que no se surti dels límits [0, 9].
;
; Variables utilitzades:
; tecla:     Variable on s'emmagatzema el caràcter llegit del teclat
; rowCursor: Valor numèric de la fila on volem posar el cursor (0-9)
; colCursor: Valor numèric de la columna on volem posar el cursor (0-9)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
moveCursor proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax
    push ebx

Esperar_tecla:
    call getch              ; Cridem getch per llegir el caràcter
    mov al, [tecla]

    cmp al, 'i'
    je Mou_amunt

    cmp al, 'k'
    je Mou_avall

    cmp al, 'j'
    je Mou_esquerra

    cmp al, 'l'
    je Mou_dreta

    cmp al, 'q'
    je Sortir

    cmp al, ' '
    je Sortir

    jmp Esperar_tecla

Mou_amunt:
    mov ebx, [rowCursor]    ; ebx = rowCursor
    cmp ebx, 0              ; Comprovem si rowCursor == 0
    je Esperar_tecla        ; Si és 0, no podem pujar més (moviment invàlid)

    dec ebx
    mov [rowCursor], ebx    ; Guardem el nou valor
    jmp Sortir

Mou_avall:
    mov ebx, [rowCursor]
    cmp ebx, 9
    je Esperar_tecla

    inc ebx
    mov [rowCursor], ebx
    jmp Sortir

Mou_dreta:
    mov ebx, [colCursor]
    cmp ebx, 9
    je Esperar_tecla

    inc ebx
    mov [colCursor], ebx
    jmp Sortir

Mou_esquerra:
    mov ebx, [colCursor]
    cmp ebx, 0
    je Esperar_tecla

    dec ebx
    mov [colCursor], ebx
    jmp Sortir

Sortir:
    call showCursor

    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
moveCursor endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Subrutina que implementa el moviment continu cridant moveCursor en bucle
; fins que es polsin les tecles ' ' (espai) o 'q' (Quit).
;
; Variables utilitzades:
; tecla: Variable on s'emmagatzema el caràcter llegit del teclat
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
moveCursorContinuous proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax

Bucle_tecles:
    call showCursor
    call moveCursor

    mov al, [tecla]

    cmp al, ' '
    je Sortir

    cmp al, 'q'
    je Sortir

    jmp Bucle_tecles

Sortir:
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
moveCursorContinuous endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Presenta el número de jugador (1, 2) a [29, 15] i la fitxa ('X', 'O') a [29, 28].
;
; |     Jugador: 1      Fitxa: X   Neighbours:       |
;
; Variables utilitzades:
; carac:     Variable on s'emmagatzema el caràcter a imprimir per pantalla
; player:    Variable que indica el jugador al que correspon el torn
; rowScreen: Fila on volem posicionar el cursor a la pantalla
; colScreen: Columna on volem posicionar el cursor a la pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
showPlayer proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax

    ; Posicionem el cursor a [29, 15]
    mov [rowScreen], 29
    mov [colScreen], 15
    call gotoxy

    ; Convertim el número (1 o 2) a caràcter ASCII ('1' o '2')
    mov eax, [player]       ; eax = 1 o 2
    add al, '0'             ; al = '1' (49) o '2' (50)

    ; Imprimim el caràcter
    mov [carac], al
    call printch

    ; Mostrar la FITXA del jugador a [29, 28]
    mov [rowScreen], 29
    mov [colScreen], 28
    call gotoxy

    mov eax, [player]
    cmp eax, 1
    je Player_X             ; Si és 1, la fitxa és 'X'

    mov [carac], 'O'        ; Si no és 1, és 2, la fitxa és 'O'
    jmp Print_Fitxa

Player_X:
    mov [carac], 'X'

Print_Fitxa:
    call printch

    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
showPlayer endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Suma el nombre de veïns ocupats al voltant de [rowCursor, colCursor], controla els límits
; del perímetre, guarda el resultat a "neighbors" i el mostra a [29, 44].
;
; |     Jugador:       Fitxa:    Neighbours: 8      |
;
; Variables utilitzades:
; carac:     Variable on s'emmagatzema el caràcter a imprimir per pantalla
; mBoard:    Matriu de 10x10 bytes que conté l'estat del tauler de joc
; pos:       Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; neighbors: Indica el nombre de veïns ocupats de la casella on està el cursor
; row:       Fila auxiliar per a calcIndex (0-9)
; col:       Columna auxiliar per a calcIndex (0-9)
; rowCursor: Fila actual del cursor (0-9)
; colCursor: Columna actual del cursor (0-9)
; rowScreen: Fila on volem posicionar el cursor a la pantalla
; colScreen: Columna on volem posicionar el cursor a la pantalla
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckAround proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov ebx, 0              ; ebx (comptador neighbors) = 0

    ; Bucle extern (row): ecx anirà de -1 a 1
    mov ecx, -1             ; ecx = desplaçament de fila
Loop_row:
    cmp ecx, 1
    jg End_Loop_row         ; Si > 1, acabem bucle extern

    ; Bucle intern (col): edx anirà de -1 a 1
    mov edx, -1             ; edx = desplaçament de columna
Loop_col:
    cmp edx, 1
    jg End_Loop_col         ; Si > 1, acabem bucle intern

    ; Ometre la casella central (0, 0)
    cmp ecx, 0
    jne Check_Limit
    cmp edx, 0
    jne Check_Limit
    jmp Next_col

Check_Limit:
    ; Comprovar límits del tauler: r_check = rowCursor + ecx
    mov eax, [rowCursor]
    add eax, ecx
    cmp eax, 0
    jl Next_col             ; Si r_check < 0, fora de límits
    cmp eax, 9
    jg Next_col             ; Si r_check > 9, fora de límits

    ; Comprovar límits del tauler: c_check = colCursor + edx
    mov edi, [colCursor]
    add edi, edx
    cmp edi, 0
    jl Next_col             ; Si c_check < 0, fora de límits
    cmp edi, 9
    jg Next_col             ; Si c_check > 9, fora de límits

    ; Guardem la fila i columna per cridar a calcIndex
    mov [row], eax
    mov [col], edi
    call calcIndex          ; 'pos' queda actualitzat

    mov esi, [pos]          ; esi = pos
    lea edi, [mBoard]       ; edi = adreça base de mBoard
    mov al, [edi + esi]     ; al = mBoard[pos]

    ; Una casella està ocupada si NO és un espai (' ')
    cmp al, ' '
    je Next_col

    inc ebx                 ; Incrementem el comptador de veïns ocupats

Next_col:
    inc edx                 ; col++
    jmp Loop_col

End_Loop_col:
    inc ecx                 ; row++
    jmp Loop_row

End_Loop_row:
    ; Guardem el total a la variable 'neighbors'
    mov [neighbors], ebx

    ; Posicionem el cursor per escriure el número a [29, 44]
    mov [rowScreen], 29
    mov [colScreen], 44
    call gotoxy

    ; Convertim el número (0..8) a caràcter ASCII
    mov eax, ebx
    add al, '0'

    mov [carac], al
    call printch

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
CheckAround endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Situa una fitxa en una posició lliure del tauler de joc si té com a mínim un veí ocupat.
; Actualitza mBoard, canvia el torn de jugador i posa insert = 1 si s'ha col·locat la fitxa.
;
; Variables utilitzades:
; tecla:     Variable on s'emmagatzema el caràcter llegit del teclat
; player:    Variable que indica el jugador al que correspon el torn
; mBoard:    Matriu de 10x10 bytes que conté l'estat del tauler de joc
; pos:       Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; neighbors: Indica el nombre de veïns ocupats de la casella on està el cursor
; row:       Fila per a calcIndex (0-9)
; col:       Columna per a calcIndex (0-9)
; rowCursor: Fila actual del cursor (0-9)
; colCursor: Columna actual del cursor (0-9)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
putPiece proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov ebx, [rowCursor]
    mov edx, [colCursor]

    call showBoard
    call showPlayer

    mov [insert], 0

    ; Moviment continu del cursor i recompte de veïns
    call moveCursorContinuous
    call CheckAround

    ; Comprovar si s'ha polsat 'q' per sortir
    mov al, [tecla]
    cmp al, 'q'
    je Sortir

    ; Comprovar si la casella està lliure
    mov eax, [rowCursor]
    mov [row], eax
    mov eax, [colCursor]
    mov [col], eax
    call calcIndex

    mov esi, [pos]
    lea edi, [mBoard]
    mov al, [edi + esi]     ; al = contingut de la casella

    cmp al, ' '             ; Està lliure?
    jne Sortir

    ; Comprovar si té veïns ocupats
    mov eax, [neighbors]
    cmp eax, 0
    je Sortir

    ; Col·locar la fitxa del jugador actual
    mov eax, [player]
    cmp eax, 1
    je P1_Fitxa
    mov cl, 'O'
    jmp Colocar_Fitxa

P1_Fitxa:
    mov cl, 'X'

Colocar_Fitxa:
    mov [edi + esi], cl     ; mBoard[pos] = fitxa

    ; Actualitzar el tauler
    call showBoard

    ; Indicar que s'ha inserit fitxa
    mov [insert], 1

    ; Canviar el torn al següent jugador
    mov eax, [player]
    cmp eax, 1
    jne Canviar_A_P1
    mov [player], 2         ; Si era 1, passar a 2
    jmp Fi_Canvi_Torn

Canviar_A_P1:
    mov [player], 1         ; Si era 2, passar a 1

Fi_Canvi_Torn:
    call showPlayer

Sortir:
    mov [rowCursor], ebx
    mov [colCursor], edx
    call showCursor

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
putPiece endp


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Comprova si hi ha un 5 en línia (horitzontal o vertical) després de col·locar una fitxa,
; o si el tauler està completament ple (empat, Winner = 3).
;
; Variables utilitzades:
; mBoard:    Matriu de 10x10 bytes que conté l'estat del tauler de joc
; pos:       Índex per a accedir a la matriu mBoard (resultat de calcIndex)
; row:       Fila per a calcIndex (0-9)
; col:       Columna per a calcIndex (0-9)
; player:    Jugador del torn actual
; insert:    Indica si s'ha produït una inserció de fitxa al tauler
; Winner:    0: sense guanyador, 1: guanya player 1, 2: guanya player 2, 3: empat
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
CheckLineHVF proc
    push ebp
    mov  ebp, esp
    ; Inici codi d'alumne de la rutina

    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov [Winner], 0
    call putPiece

    ; Comprovar si s'ha inserit fitxa o s'ha cancel·lat
    mov eax, [insert]
    cmp eax, 0
    je Fin_CheckLine_Final

    ; Si player és 2 ara, vol dir que acaba de tirar el jugador 1 ('X')
    mov eax, [player]
    cmp eax, 2
    je Acaba_De_Tirar_P1

    mov dl, 'O'             ; Busquem ratxa de 'O'
    mov dh, 2               ; Si guanya, el guanyador és 2
    jmp Inicio_Escaneo

Acaba_De_Tirar_P1:
    mov dl, 'X'             ; Busquem ratxa de 'X'
    mov dh, 1               ; Si guanya, el guanyador és 1

Inicio_Escaneo:
    ; 1. Comprovació horitzontal
    mov ecx, 0              ; Comptador de files
Loop_H_Fila:
    cmp ecx, 10
    jge Fin_Horizontal_Scan

    mov ebx, 0              ; Comptador de columnes
    mov edi, 0              ; Comptador de fitxes seguides

Loop_H_Col:
    cmp ebx, 10
    jge Siguiente_H_Fila

    mov [row], ecx
    mov [col], ebx
    call calcIndex

    mov esi, [pos]
    lea eax, [mBoard]
    mov al, [eax + esi]

    cmp al, dl
    jne Reset_H_Count

    inc edi
    cmp edi, 5
    je Hay_Victoria
    jmp Next_H_Col

Reset_H_Count:
    mov edi, 0

Next_H_Col:
    inc ebx
    jmp Loop_H_Col

Siguiente_H_Fila:
    inc ecx
    jmp Loop_H_Fila

Fin_Horizontal_Scan:
    ; 2. Comprovació vertical
    mov ebx, 0              ; Comptador de columnes
Loop_V_Col:
    cmp ebx, 10
    jge Check_Full_Board_End

    mov ecx, 0              ; Comptador de files
    mov edi, 0              ; Comptador de fitxes seguides

Loop_V_Row:
    cmp ecx, 10
    jge Siguiente_V_Col

    mov [row], ecx
    mov [col], ebx
    call calcIndex

    mov esi, [pos]
    lea eax, [mBoard]
    mov al, [eax + esi]

    cmp al, dl
    jne Reset_V_Count

    inc edi
    cmp edi, 5
    je Hay_Victoria
    jmp Next_V_Row

Reset_V_Count:
    mov edi, 0

Next_V_Row:
    inc ecx
    jmp Loop_V_Row

Siguiente_V_Col:
    inc ebx
    jmp Loop_V_Col

Hay_Victoria:
    movzx eax, dh
    mov [Winner], eax       ; Guardem el guanyador (1 o 2)
    jmp Fin_CheckLine_Final

Check_Full_Board_End:
    ; 3. Comprovació de tauler ple (empat)
    mov ecx, 0
    lea ebx, [mBoard]
Bucle_Buscar_Vacio:
    cmp ecx, 100
    jge Es_Empate_Final     ; Si no queden espais lliures -> Empat

    cmp byte ptr [ebx + ecx], ' '
    je Fin_CheckLine_Final  ; Hi ha un buit, continuem jugant

    inc ecx
    jmp Bucle_Buscar_Vacio

Es_Empate_Final:
    mov [Winner], 3         ; Codi 3 = empat

Fin_CheckLine_Final:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax

    ; Fi codi d'alumne de la rutina
    mov esp, ebp
    pop ebp
    ret
CheckLineHVF endp

END
