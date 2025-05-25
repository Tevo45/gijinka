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
    kernel : ORIGIN = 0x400000, LENGTH = 1440k
}

SECTIONS
{
    .vbr :
    {
        *(.text.vbr)
        . = ORIGIN(loader) + 510;
        BYTE(0x55) BYTE(0xaa)
    } > loader

    .boot :
    {
        *(.*.boot)
    } > loader

    boot$load_base = LOADADDR(.boot);

    boot$image_size = LOADADDR(.kernel) + SIZEOF(.kernel) - LOADADDR(.vbr);
    boot$size_in_sectors = ALIGN(boot$image_size, 512)/512;
    boot$sectors_to_load = boot$size_in_sectors - 1;

    .kernel : ALIGN(0x1000)
    {
        *(.text .text.*)
        *(.data .data.*)
    } > kernel AT> loader

    kernel$kernel_base = LOADADDR(.kernel);
    kernel$virtual_base = ADDR(.kernel);
    kernel$page_count = ALIGN(SIZEOF(.kernel), 0x1000)/0x1000;

    .heap :
    {
        vmm$zero_base = ABSOLUTE(.);

        . = ALIGN(0x1000);
        vmm$page_directory = .;
        . = . + 0x1000;
        /*
         * A table for the 0..1MB range + enough tables for holding
         * the pages to static kernel data. Tables for the v86 sandbox
         * can be dynamically allocated from the heap.
         */
        vmm$page_table_count = 1 + ALIGN(SIZEOF(.kernel), 0x1000*0x400)/0x1000/0x400;
        vmm$page_tables = .;
        . = . + 0x1000 * vmm$page_table_count;

        *(.bss .bss.*)

        vmm$zero_length = . - vmm$zero_base;

        . = ALIGN(0x1000);
        vmm$break = .;
    } > kernel

    vmm$physical_to_virtual = kernel$virtual_base - kernel$kernel_base;

    /*
     * phys$ contains the corresponding physical addresses of certain
     * vmm$ symbols
     */
    phys$break          = vmm$break          - vmm$physical_to_virtual;
    phys$zero_base      = vmm$zero_base      - vmm$physical_to_virtual;
    phys$page_directory = vmm$page_directory - vmm$physical_to_virtual;
    phys$page_tables    = vmm$page_tables    - vmm$physical_to_virtual;
}
