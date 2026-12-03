INCLUDE Irvine32.inc

PLAYER_ROW = 20
FIELD_W    = 40
NUM_OBS    = 5

.data
playerX BYTE 20
obsX    BYTE NUM_OBS DUP(0)
obsY    BYTE NUM_OBS DUP(0)
score   DWORD 0

.code
main PROC
    call Clrscr
    call draw_player
    call WaitMsg
    exit
main ENDP

draw_player PROC
    mov dh, PLAYER_ROW
    mov dl, playerX
    call Gotoxy
    mov al, '@'
    call WriteChar
    ret
draw_player ENDP

END main
