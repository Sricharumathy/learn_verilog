module wr_handle(input wclk,wrst_n,wr_en,input [3:0] rd_gptr,output reg [3:0] wr_gptr,output reg [3:0] wr_bptr, output  full);
reg [3:0] rd_q1,rd_syn;
always @(posedge wclk or negedge wrst_n) begin
	if(!wrst_n) begin
		rd_q1<=4'b0;
		rd_syn<=4'b0;
	end
	else begin
		rd_q1<=rd_gptr;
		rd_syn<=rd_q1;
	end
end
reg[3:0] wr_bptr_next;
reg [3:0] wr_gptr_next;
always @(posedge wclk or negedge wrst_n) begin
	if(!wrst_n)
		wr_bptr<=4'b0;
	else if(wr_en && !full)
		wr_bptr_next<=wr_bptr+1;
	else
		wr_bptr_next<=wr_bptr;
end
always @(*) begin
    wr_gptr_next[3] = wr_bptr_next[3];
    wr_gptr_next[2] = wr_bptr_next[3] ^ wr_bptr_next[2];
    wr_gptr_next[1] = wr_bptr_next[2] ^ wr_bptr_next[1];
    wr_gptr_next[0] = wr_bptr_next[1] ^ wr_bptr_next[0];
end
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        wr_bptr <= 4'b0000;
        wr_gptr <= 4'b0000;
    end
    else begin
        wr_bptr <= wr_bnptr_next;
        wr_gptr <= wr_gptr_next;
    end
end
assign full = wr_gptr_next[3:2]!=rd_syn[3:2] && wr_gptr_next[1:0]==rd_syn[1:0];
endmodule
