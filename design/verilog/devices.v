`timescale 1 ns / 100 ps

module devices (BUS_A, BUS_D, BUS_R, BUS_W, PIC_I);

   inout [15:0] BUS_D ;
   input [22:0] BUS_A ;
   input        BUS_R ;
   input        BUS_W ;
   output 		PIC_I ;

   reg   [15:0] mem [0:1<<23];

   assign BUS_D = (BUS_R & !BUS_W) ? mem[BUS_A] : 16'bZ;
   assign PIC_I = 1'b0;

   always @(BUS_W)
	  #100
      if (BUS_W)
        mem[BUS_A] = BUS_D;

endmodule
