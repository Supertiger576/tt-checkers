`default_nettype none

module tt_um_checkers #(
  parameter [2:0] black = 3'b001, 
  parameter [2:0] k_black = 3'b010, 
  parameter [2:0] red = 3'b011,
  parameter [2:0] k_red = 3'b100, 
  parameter H_DISPLAY       = 640,
  parameter V_DISPLAY       = 480

)(
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);
  wire hsync;
  wire vsync;
  wire [9:0] pix_x;
  wire [9:0] pix_y;
  reg [1:0] r;
  reg [1:0] g;
  reg [1:0] b;
  wire [2:0] board_new [7:0][7:0];  
  wire valid_move;
  wire [15:0] empty_it_flat;
  wire [15:0] empty_this_flat;
  wire [7:0] empty_it [0:1];
  wire [7:0] empty_this [0:1];
  assign empty_it[1] = empty_it_flat[15:8];
  assign empty_it[0] = empty_it_flat[7:0];
  assign empty_this[1] = empty_this_flat[15:8];
  assign empty_this[0] = empty_this_flat[7:0];
  wire [2:0] turn;
  wire king;
  wire [15:0] pos_flat;
  wire [191:0] board_flat;

  wire [7:0] pos [0:1];
  assign pos[1] = pos_flat[15:8];
  assign pos[0] = pos_flat[7:0];

  boards board_setup(
      .clk(clk),
      .rst_n(rst_n),
      .valid_move(valid_move),
      .board_flat(board_flat),
      .turn(turn),
      .king(king),
      .pos_flat(pos_flat),
      .empty_it_flat(empty_it_flat),
      .empty_this_flat(empty_this_flat)
  );

  genvar i, j;
  generate
      for (i = 0; i < 8; i = i + 1) begin
          for (j = 0; j < 8; j = j + 1) begin
              assign board_new[i][j] =
                  board_flat[((i*8+j)*3) +: 3];
          end
      end
  endgenerate

  vga_out hvsync(
    .clk(clk),
    .rst_n(rst_n),
    .hsync(hsync),
    .vsync(vsync),
    .pix_x(pix_x),
    .pix_y(pix_y)
  );
  moves turns(
    .clk(clk),
    .rst_n(rst_n),
    .ui_in(ui_in),
    .pos_flat(pos_flat),
    .board(board_flat),
    .valid_move_2(valid_move),
    .prev_pos_flat(empty_it_flat),
    .turn(turn),
    .king(king),
    .empty_this(empty_this_flat)
    );
wire [9:0] x_offset = pix_x - 10'd40;
wire [9:0] y_offset = pix_y - 10'd40;

wire [9:0] x_div_full = x_offset / 10'd50;
wire [9:0] y_div_full = y_offset / 10'd50;

wire [9:0] x_circle_full = x_offset % 10'd50;
wire [9:0] y_circle_full = y_offset % 10'd50;

wire [2:0] x_div = x_div_full[2:0];
wire [2:0] y_div = y_div_full[2:0];

wire [5:0] x_circle = x_circle_full[5:0];
wire [5:0] y_circle = y_circle_full[5:0];
reg signed [2:0] index;
always @(*) begin
  
    r  = 2'b01;
    g = 2'b01;
    b  = 2'b01;

    index = board_new[y_div][x_div];
    if (pix_x < H_DISPLAY && pix_y < V_DISPLAY) begin
      if(pix_x>=40&&pix_x<440&&pix_y>=43&&pix_y<440) begin
        r  = 2'b01;
        g = 2'b01;
        b  = 2'b01;
      
      if ((pix_x>=80)&
      (x_circle) < 3 ||
      (y_circle) < 3) begin
          r   = 2'b11;
          g = 2'b01;
          b  = 2'b01;
      
      end 
        if ((((x_circle-25) * (x_circle-25))) + ((((y_circle-25) * (y_circle-25)))) <= 225) begin
          if((index == black)|| (index == k_black)) begin
            r = 2'b00;
            g = 2'b00;
            b = 2'b00;
          end else
            if((index==red)||(index == k_red)) begin
              r = 2'b11;
              g = 2'b00;
              b = 2'b00;
            end 
          if((index == k_black)||(index == k_red)) begin
            b = 2'b10;
          end 

    if (((x_div) == {24'b0, pos[0]}) &&
        (((y_div) == {24'b0, pos[1]}))) begin
        g = 2'b11;
    end
        end 
    end

      end 
    end 
    

  assign uo_out = {hsync, b[0], g[0], r[0], vsync, b[1], g[1], r[1]};
  assign uio_oe = 8'b0;
  assign uio_out = 8'b0;
  wire _unused_ok_ = &{uio_in,  ena};



endmodule
