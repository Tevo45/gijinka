OUTPUT_FORMAT(elf32-i386)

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

    /* in case we ever decide to do multi-level loading */
    .boot :
    {
        *(.*.boot)
    }

    .text :
    {
        *(.text .text.*)
    }

    .data :
    {
        *(.data .data.*)
    }

    heap = .;

    image_size      = . - image_start;
    size_in_sectors = (image_size + 511)/ 512;
    sectors_to_load = size_in_sectors - 1;
}
