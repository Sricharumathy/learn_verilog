module rd_handle(input rclk,rrst_n,rd_en,input [3:0] wr_gptr,output reg [3:0] rd_gptr,output reg [3:0] rd_bptr, output  empty);
reg [3:0] wr_q1,wr_syn;
always @(posedge rclk or negedge rrst_n) begin
        if(!rrst_n) begin
                wr_q1<=4'b0;
                wr_syn<=4'b0;
        end
        else begin
                wr_q1<=wr_gptr;
                wr_syn<=wr_q1;
        end
end
reg[3:0] rd_bptr_next;
reg [3:0] rd_gptr_next;
always @(posedge wclk or negedge wrst_n) begin
        if(!rrst_n)
                rd_bptr<=4'b0;
        else if(wr_en && !full)
                rd_bptr_next<=rd_bptr+1;
        else
                rd_bptr_next<=rd_bptr;
end
always @(*) begin
    rd_gptr_next[3] = rd_bptr_next[3];
    rd_gptr_next[2] = rd_bptr_next[3] ^ rd_bptr_next[2];
    rd_gptr_next[1] = rd_bptr_next[2] ^ rd_bptr_next[1];
    rd_gptr_next[0] = rd_bptr_next[1] ^ rd_bptr_next[0];
end
always @(posedge wclk or negedge wrst_n) begin
    if (!wrst_n) begin
        rd_bptr <= 4'b0000;
        rd_gptr <= 4'b0000;
    end
    else begin
        rd_bptr <= wr_bnptr_next;
        rd_gptr <= wr_gptr_next;
    end
end
assign empty = rd_gptr_next==wr_syn;
endmodule
