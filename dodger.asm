INCLUDE Irvine32.inc

PLAYER_ROW = 20
FIELD_W    = 40
NUM_OBS    = 5

.data
playerX   BYTE 20
obsX      BYTE NUM_OBS DUP(0)
obsY      BYTE NUM_OBS DUP(0)
score     DWORD 0
scoreMsg  BYTE "Score: ",0
gameOver  BYTE 0
overMsg   BYTE "GAME OVER",0
delayMs   DWORD 100
againMsg  BYTE "Play again? (y/n): ",0
highScore DWORD 0
bestMsg   BYTE "Best: ",0

.code
draw_player PROC
    mov dh, PLAYER_ROW
    mov dl, playerX
    call Gotoxy
    mov al, '@'
    call WriteChar
    ret
draw_player ENDP

erase_player PROC
    mov dh, PLAYER_ROW
    mov dl, playerX
    call Gotoxy
    mov al, ' '
    call WriteChar
    ret
erase_player ENDP

handle_input PROC
    call ReadKey
    jz HI_Done
    cmp al, 'a'
    je HI_Left
    cmp al, 'd'
    je HI_Right
    cmp al, 'q'
    je HI_Quit
    jmp HI_Done
HI_Left:
    cmp playerX, 1
    jbe HI_Done
    dec playerX
    jmp HI_Done
HI_Right:
    cmp playerX, FIELD_W
    jae HI_Done
    inc playerX
    jmp HI_Done
HI_Quit:
    mov gameOver, 1
HI_Done:
    ret
handle_input ENDP

draw_field PROC
    mov dh, 0
DF_Loop:
    mov dl, 0
    call Gotoxy
    mov al, '|'
    call WriteChar
    mov dl, FIELD_W+1
    call Gotoxy
    call WriteChar
    inc dh
    cmp dh, PLAYER_ROW+2
    jb DF_Loop
    ret
draw_field ENDP

spawn_obstacle PROC
    mov eax, FIELD_W
    call RandomRange
    inc al
    mov obsX[esi], al
    mov obsY[esi], 0
    ret
spawn_obstacle ENDP

init_obstacles PROC
    mov esi, 0
IO_Loop:
    call spawn_obstacle
    mov eax, PLAYER_ROW
    call RandomRange
    mov obsY[esi], al
    inc esi
    cmp esi, NUM_OBS
    jb IO_Loop
    ret
init_obstacles ENDP

draw_obstacles PROC
    mov esi, 0
DO_Loop:
    mov dl, obsX[esi]
    mov dh, obsY[esi]
    call Gotoxy
    mov al, bl
    call WriteChar
    inc esi
    cmp esi, NUM_OBS
    jb DO_Loop
    ret
draw_obstacles ENDP

move_obstacles PROC
    mov esi, 0
MO_Loop:
    inc obsY[esi]
    cmp obsY[esi], PLAYER_ROW
    jb MO_Next
    ja MO_Respawn
    mov al, obsX[esi]
    cmp al, playerX
    jne MO_Next
    mov gameOver, 1
    jmp MO_Next
MO_Respawn:
    inc score
    cmp delayMs, 40
    jbe MO_Spawn
    sub delayMs, 2
MO_Spawn:
    call spawn_obstacle
MO_Next:
    inc esi
    cmp esi, NUM_OBS
    jb MO_Loop
    ret
move_obstacles ENDP

draw_score PROC
    mov dh, PLAYER_ROW+3
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET scoreMsg
    call WriteString
    mov eax, score
    call WriteDec
    ret
draw_score ENDP

reset_game PROC
    mov playerX, 20
    mov score, 0
    mov gameOver, 0
    mov delayMs, 100
    call init_obstacles
    ret
reset_game ENDP

main PROC
    call Randomize
NewGame:
    call reset_game
    call Clrscr
    call draw_field
GameLoop:
    mov eax, delayMs
    call Delay
    mov bl, ' '
    call draw_obstacles
    call erase_player
    call handle_input
    call move_obstacles
    mov bl, '#'
    call draw_obstacles
    call draw_player
    call draw_score
    cmp gameOver, 1
    jne GameLoop
    mov dh, PLAYER_ROW+5
    mov dl, 0
    call Gotoxy
    mov edx, OFFSET overMsg
    call WriteString
    call Crlf
    mov eax, score
    cmp eax, highScore
    jbe NoBest
    mov highScore, eax
NoBest:
    mov edx, OFFSET bestMsg
    call WriteString
    mov eax, highScore
    call WriteDec
    call Crlf
    mov eax, 500
    call Delay
Flush:
    call ReadKey
    jnz Flush
    mov edx, OFFSET againMsg
    call WriteString
    call ReadChar
    cmp al, 'y'
    je NewGame
    exit
main ENDP
END main
