OUTPUT_FORMAT(elf32-i386)

MEMORY
{
    /*
     * do I *need* to specify LENGTH? I don't really know how long
     * kernel would be, for example (adding .bss and similar
     * nonloadable sections it might go well beyond the 1440k
     * specified here)
     */
    loader : ORIGIN = 0x7c00, LENGTH = 1440k
    kernel : ORIGIN = 0x1000000, LENGTH = 1440k
}

SECTIONS
{
    .text.vbr :
    {
        *(.text.vbr)
        . = ORIGIN(loader) + 510;
        BYTE(0x55) BYTE(0xaa)
    } > loader

    .boot :
    {
        *(.*.boot)
    } > loader

    .text :
    {
        *(.text .text.*)
    } > kernel AT> loader

    .data :
    {
        *(.data .data.*)
    } > kernel AT> loader

    .bss :
    {
        heap = .;
    } > kernel

    load_base = LOADADDR(.boot);
    kernel_base = LOADADDR(.text);
    virtual_base = ADDR(.text);

    bss_base = ADDR(.bss);
    bss_length = SIZEOF(.bss);

    image_size = LOADADDR(.data) + SIZEOF(.data) - LOADADDR(.text.vbr);
    size_in_sectors = ALIGN(image_size, 512)/512;
    sectors_to_load = size_in_sectors - 1;
}
