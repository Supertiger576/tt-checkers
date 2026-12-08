module vga_out #(
  parameter H_DISPLAY       = 640,
  parameter H_BACK          =  48,
  parameter H_FRONT         =  16,
  parameter H_SYNC          =  96,
  parameter V_DISPLAY       = 480, 
  parameter V_TOP           =  33,
  parameter V_BOTTOM        =  10,
  parameter V_SYNC          =   2,
  parameter H_SYNC_START    = H_DISPLAY + H_FRONT,
  parameter H_SYNC_END      = H_DISPLAY + H_FRONT + H_SYNC - 1,
  parameter H_MAX           = H_DISPLAY + H_BACK + H_FRONT + H_SYNC - 1,
  parameter V_SYNC_START    = V_DISPLAY + V_BOTTOM,
  parameter V_SYNC_END      = V_DISPLAY + V_BOTTOM + V_SYNC - 1,
  parameter V_MAX           = V_DISPLAY + V_TOP + V_BOTTOM + V_SYNC - 1
)(
  input wire clk,
  input wire rst_n,
  output reg hsync, 
  output reg vsync,
  output reg [9:0] pix_x,
  output reg  [9:0] pix_y

);
  wire hmaxxed = (pix_x == H_MAX) || !rst_n;
  wire vmaxxed = (pix_y == V_MAX) || !rst_n;
  always @(posedge clk) begin
    hsync <= ~(pix_x>=H_SYNC_START && pix_x<=H_SYNC_END);
    if(hmaxxed)
      pix_x <= 0;
    else
      pix_x <= pix_x + 1;
  end

  always @(posedge clk)
  begin
    vsync <= ~(pix_y>=V_SYNC_START && pix_y<=V_SYNC_END);
    if(hmaxxed)
      if (vmaxxed)
        pix_y <= 0;
      else
        pix_y <= pix_y + 1;
  end

endmodule
