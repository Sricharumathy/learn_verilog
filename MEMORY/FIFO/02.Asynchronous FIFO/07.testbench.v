module tb;
  reg wclk, rclk, rst_n, wenb, renb;
  reg [7:0] data_in;
  wire [7:0] data_out;
  wire full, empty;

  topmodule dut(.wclk(wclk), .rclk(rclk), .rst_n(rst_n), .wenb(wenb), .renb(renb),
                .data_in(data_in), .data_out(data_out), .full(full), .empty(empty));

  initial begin
    wclk = 0;
    forever #5 wclk = ~wclk;
  end

  initial begin
    rclk = 0;
    forever #7 rclk = ~rclk;
  end

  initial begin
    $dumpfile("tb.vcd");
    $dumpvars(0, tb);
  end

  initial begin
    rst_n = 0;
    wenb = 0;
    renb = 0;
    data_in = 0;

    $display("Reset is Activated %0t", $time);
    repeat(3) @(posedge wclk);
    @(negedge wclk);
    rst_n = 1;
    $display("Reset is DeActivated %0t", $time);

    if (full === 1'b0 && empty === 1'b1)
      $display("Pass: FIFO RESET SUCCESSFUL");
    else
      $display("Fail: FIFO RESET");

    for (int i = 0; i < 8; i++) begin
      @(negedge wclk);
      wenb = 1;
      data_in = 8'd7 + i;
      @(posedge wclk);
      #1;
      $display("Write: data=%0d , full=%0b", data_in, full);
    end

    @(negedge wclk);
    wenb = 0;
    data_in = 0;

    repeat(3) @(posedge wclk);
    if (full === 1'b1)
      $display("Full DETECTED");
    else
      $display("ERROR: full=%b, expected 1", full);

    for (int i = 0; i < 8; i++) begin
      @(negedge rclk);
      renb = 1;
      @(posedge rclk);
      #1;
      $display("READ: data=%0d , empty=%0b", data_out, empty);
    end

    @(negedge rclk);
    renb = 0;

    repeat(3) @(posedge rclk);
    if (empty === 1'b1)
      $display("EMPTY DETECTED");
    else
      $display("ERROR: empty=%b, expected 1", empty);

    #300;
    $finish;
  end

  initial begin
    #100000;
    $display("TIMEOUT");
    $finish;
  end
endmodule
