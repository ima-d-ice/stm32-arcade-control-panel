/* =====================================================
   STM32F401RE LINKER SCRIPT
   Architecture: ARM Cortex-M4
   Flash:        512 KB
   SRAM:         96 KB
   ===================================================== */

ENTRY(Reset_Handler)


/* =====================================================
   MEMORY REGIONS
   ===================================================== */

MEMORY
{
    FLASH (rx)  : ORIGIN = 0x08000000, LENGTH = 512K
    SRAM  (rwx) : ORIGIN = 0x20000000, LENGTH = 96K
}


/* =====================================================
   STACK AND HEAP CONFIGURATION
   ===================================================== */

_estack = ORIGIN(SRAM) + LENGTH(SRAM);

_Min_Heap_Size  = 0x200;
_Min_Stack_Size = 0x1000;

__StackTop   = _estack;
__StackLimit = _estack - _Min_Stack_Size;


/* =====================================================
   SECTIONS
   ===================================================== */

SECTIONS
{

    /* -----------------------------------------------
       1. INTERRUPT VECTOR TABLE
       ----------------------------------------------- */

    .isr_vector :
    {
        . = ALIGN(4);

        KEEP(*(.isr_vector))

        . = ALIGN(4);

    } > FLASH


    /* -----------------------------------------------
       2. PROGRAM CODE
       ----------------------------------------------- */

    .text :
    {
        . = ALIGN(4);

        *(.text)
        *(.text*)

        *(.glue_7)
        *(.glue_7t)

        KEEP(*(.init))
        KEEP(*(.fini))

        . = ALIGN(4);

    } > FLASH


    /* -----------------------------------------------
       3. READ-ONLY DATA
       ----------------------------------------------- */

    .rodata :
    {
        . = ALIGN(4);

        *(.rodata)
        *(.rodata*)

        . = ALIGN(4);

    } > FLASH


    /* -----------------------------------------------
       4. ARM EXCEPTION INDEX SECTIONS
       ----------------------------------------------- */

    .ARM.extab :
    {
        . = ALIGN(4);

        *(.ARM.extab*)
        *(.gnu.linkonce.armextab.*)

    } > FLASH


    .ARM.exidx :
    {
        . = ALIGN(4);

        __exidx_start = .;

        *(.ARM.exidx*)
        *(.gnu.linkonce.armexidx.*)

        __exidx_end = .;

        . = ALIGN(4);

    } > FLASH


    /* -----------------------------------------------
       5. INITIALIZED DATA
       ----------------------------------------------- */

    .data :
    {
        . = ALIGN(4);

        _sdata = .;

        *(.data)
        *(.data*)

        *(.gnu.linkonce.d.*)

        . = ALIGN(4);

        _edata = .;

    } > SRAM AT > FLASH


    /* Load address of .data in Flash */

    _sidata = LOADADDR(.data);


    /* -----------------------------------------------
       6. ZERO-INITIALIZED DATA
       ----------------------------------------------- */

    .bss (NOLOAD) :
    {
        . = ALIGN(4);

        _sbss = .;
        __bss_start__ = .;

        *(.bss)
        *(.bss*)

        *(COMMON)

        . = ALIGN(4);

        _ebss = .;
        __bss_end__ = .;

    } > SRAM


    /* -----------------------------------------------
       7. NO-INITIALIZATION DATA
       ----------------------------------------------- */

    .noinit (NOLOAD) :
    {
        . = ALIGN(4);

        *(.noinit)
        *(.noinit*)

        . = ALIGN(4);

    } > SRAM


    /* -----------------------------------------------
       8. HEAP AND STACK BOUNDARIES
       ----------------------------------------------- */

    . = ALIGN(8);

    __ram_static_end__ = .;

    __end__ = .;
    _end = .;
    end = .;

    __HeapBase  = __ram_static_end__;
    __HeapLimit = __StackLimit;


}


/* =====================================================
   MEMORY SAFETY CHECK
   ===================================================== */

ASSERT(
    __HeapBase + _Min_Heap_Size <= __HeapLimit,
    "SRAM overflow: insufficient space for heap and stack"
)