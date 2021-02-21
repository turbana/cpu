;;;@;;; sim arguments: --raise-irq-6 67

;;; This files contains tests for the timing of interrupts and HALT instructions

	.set	PIC_ADDR,	0xFF80
	.set	ICW1,		0x0010
	.set	ICW2,		idt
	.set	EOI,		0x20


	.data
	.zero	32
stack:


	.text
	;; initial tests to ensure .delay macro works properly
	add	$1, $0, $0	; |@| 4 ($1=0000)
	addi	$1, 1		; |@| 5 ($1=0001)
	.delay	$7, 2		; |@| 7 ($1=0001)
	addi	$1, 1		; |@| 8 ($1=0002)
	.delay	$7, 20		; |@| 28 ($1=0002)
	addi	$1, 1		; |@| 29 ($1=0003)
	.delay	$7, 13		; |@| 42 ($1=0003)
	addi	$1, 1		; |@| 43 ($1=0004)
	.delay	$7, 9		; |@| 52 ($1=0004)
	addi	$1, 1		; |@| 53 ($1=0005)

	;; program PIC
	.ldi	$5, PIC_ADDR	; load &PIC
	.ldi	$6, ICW1	; send ICW1
	stw	0($5), $6	;
	.ldi	$6, ICW2	; send ICW2
	stw	1($5), $6
	.ldi	$6, EOI		; pre-load EOI

	;; enable interrupts
	lcr	$2, $cr1
	or	$2, $2, 1
	scr	$cr1, $2

	addi	$1, 1		; |@| 67 ($1=0006)
	;; raise interrupt on 67 (next two instructions should execute first)
	addi	$1, 1		; |@| 68 ($1=0007)
	addi	$1, 1		; |@| 69 ($1=0008)
	addi	$1, 1		; |@| 70 ($1=0008)
				; |@| 85 ($1=0009)

	.delay	$7, 500


	;; |@| 150 ($0=0000)
	halt


irq6:	stw	0($5), $6	;send EOI
	iret


	;; interrupt descriptor table
	.align	8
idt:	iret			; IRQ0
	iret			; IRQ1
	iret			; IRQ2
	iret			; IRQ3
	iret			; IRQ4
	iret			; IRQ5
	jmp	irq6		; IRQ6 (555 timer)
	iret			; IRQ7
