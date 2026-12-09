

module boards #(
  parameter [2:0] black = 3'b001, 
  parameter [2:0] k_black = 3'b010, 
  parameter [2:0] red = 3'b011,
  parameter [2:0] k_red = 3'b100, 
  parameter [2:0] empty = 3'b000

)(
    input  wire       clk,      // clock
    input  wire       rst_n,     // reset_n - low to reset
    input wire [15:0] pos_flat,
    input wire valid_move,
    input wire [15:0] empty_it_flat,
    input wire [15:0] empty_this_flat,
    input wire king,
    output reg [2:0] turn,
    output wire [191:0] board_flat

);
wire [7:0] pos [0:1];
assign pos[1] = pos_flat[15:8];
assign pos[0] = pos_flat[7:0];
wire [7:0] empty_it [0:1];
wire [7:0] empty_this [0:1];
assign empty_it[1] = empty_it_flat[15:8];
assign empty_it[0] = empty_it_flat[7:0];
assign empty_this[1] = empty_this_flat[15:8];
assign empty_this[0] = empty_this_flat[7:0];
reg [2:0] board [7:0][7:0];

genvar r, c;
generate
    for (r = 0; r < 8; r = r + 1) begin : gen_r
        for (c = 0; c < 8; c = c + 1) begin : gen_c
            assign board_flat[((r*8+c)*3) +: 3] = board[r][c];
        end
    end
endgenerate
integer i; 
integer j;
  always@(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      turn <= black;
      for (i=0; i<8; i = i + 1) begin
        for (j=0; j<8; j = j + 1) begin
          if ((i+j) % 2 != 0) begin
            board[i][j] <= empty;
            if ((i!=4)) begin
              if ((i<3)) begin
                board[i][j] <= black;
              end else begin
                if ((i>4)) begin
                  board[i][j] <= red;
                end 
              end
            end
          end else begin
            board[i][j] <= empty;
          end
        end 
      end
    end else begin
      if (valid_move) begin
        if ((empty_it[1] < 8'd8) && (empty_it[0] < 8'd8)) begin 
          board[empty_it[1][2:0]][empty_it[0][2:0]] <= empty;
        end 
        if ((empty_this[1] < 8'd8) && (empty_this[0] < 8'd8)) begin 
          board[empty_this[1][2:0]][empty_this[0][2:0]] <= empty;
        end 
        if(turn==red) begin
          if(((king)&&((pos[1] < 8'd8) && (pos[0] < 8'd8)))||(pos[1] == 0)) begin
            board[pos[1][2:0]][pos[0][2:0]] <= k_red;
          end else begin
            if ((pos[1] < 8'd8) && (pos[0] < 8'd8)) begin 
              board[pos[1][2:0]][pos[0][2:0]] <= red;
            end 
          end 
          turn <= black;

        end else if (turn==black) begin
          if(((king)&&((pos[1] < 8'd8) && (pos[0] < 8'd8)))||(pos[1]==7)) begin 
            board[pos[1][2:0]][pos[0][2:0]] <= k_black;
          end else begin
            if ((pos[1] < 8'd8) && (pos[0] < 8'd8)) begin 
              board[pos[1][2:0]][pos[0][2:0]] <= black;
            end 
          end 
          turn <= red;
        end 
  end 
    end  
end 
endmodule
