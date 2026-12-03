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

handle_input PROC
    call ReadKey
    jz HI_Done
    cmp al, 'a'
    je HI_Left
    cmp al, 'd'
    je HI_Right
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
HI_Done:
    ret
handle_input ENDP

erase_player PROC
    mov dh, PLAYER_ROW
    mov dl, playerX
    call Gotoxy
    mov al, ' '
    call WriteChar
    ret
erase_player ENDP

main PROC
    call Randomize
    call Clrscr
GameLoop:
    mov eax, 80
    call Delay
    call erase_player
    call handle_input
    call draw_player
    jmp GameLoop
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
