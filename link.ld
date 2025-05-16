OUTPUT_FORMAT(binary)

SECTIONS
{
    . = 0x7c00;
    image_start = .;

    .text.vbr :
    {
        *(.text.vbr)
    }

    . = 0x7c00 + 510;
    .magic :
    {
        BYTE(0x55) BYTE(0xaa)
    }

    load_base = .;

    .text :
    {
        *(.text.boot)
        *(.text .text.*)
    }

    image_size      = . - image_start;
    size_in_sectors = (image_size + 511)/ 512;
    sectors_to_load = size_in_sectors - 1;
}
