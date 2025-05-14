OUTPUT_FORMAT(binary)

SECTIONS
{
    . = 0x7c00;
    .text :
    {
        *(.text.vbr)
        *(.text .text.*)
    }

    . = 0x7c00 + 510;
    .magic :
    {
        BYTE(0x55) BYTE(0xaa)
    }
}
