module accept #(
  parameter [2:0] black = 3'b001, 
  parameter [2:0] k_black = 3'b010, 
  parameter [2:0] red = 3'b011,
  parameter [2:0] k_red = 3'b100, 
  parameter [2:0] empty = 3'b000
)(
    input  wire       clk,      // clock
    input  wire       rst_n,     // reset_n - low to reset
    input wire [191:0] board_flat,
    input wire [15:0] pos_flat,
    input wire [15:0] new_pos_flat,
    input wire [2:0] turn, 
    output reg valid_move,
    output reg king, 
    output reg [15:0] empty_this

);

  wire signed [8:0] diff0 = (new_pos[0] - pos[0]);
  wire signed [8:0] diff1 = (new_pos[1] - pos[1]);

  wire [7:0] pos [0:1];
  wire [7:0] new_pos [0:1];

  assign pos[0] = pos_flat[7:0];
  assign pos[1] = pos_flat[15:8];

  assign new_pos[0] = new_pos_flat[7:0];
  assign new_pos[1] = new_pos_flat[15:8];


  wire [2:0] board [7:0][7:0];  


  genvar i, j;
  generate
      for (i = 0; i < 8; i = i + 1) begin
          for (j = 0; j < 8; j = j + 1) begin
              assign board[i][j] =
                  board_flat[((i*8+j)*3) +: 3];
          end
      end
  endgenerate

always @(*) begin
    valid_move = 1'b0;
    king = 1'b0;
    empty_this = 16'hFFFF;
  if (((diff0 == 1) || (diff0 == -1))&&(((diff1 == 1) || (diff1 == -1)))) begin
    if((board[new_pos[1][2:0]][new_pos[0][2:0]] == empty)) begin
      if((turn == black)&&(board[pos[1][2:0]][pos[0][2:0]] ==black || (board[pos[1][2:0]][pos[0][2:0]]==k_black))) begin
        if(board[pos[1][2:0]][pos[0][2:0]]!=k_black) begin
          if(pos[1]<new_pos[1]) begin
            valid_move = 1'b1;
            king = 1'b0;
          end 
        end else begin
            valid_move = 1'b1;
            king = 1'b1;

        end 
      end else if ((turn == red)&&(board[pos[1][2:0]][pos[0][2:0]] == red || (board[pos[1][2:0]][pos[0][2:0]]==k_red))) begin
        if(board[pos[1][2:0]][pos[0][2:0]]!=k_red) begin
          if(pos[1]>new_pos[1]) begin
            valid_move = 1'b1;
            king = 1'b0;
          end 
        end else begin
            valid_move = 1'b1;
            king = 1'b1;
        end 
      end 
    end 
  end else if (((diff0 == 2) || (diff0 == -2))&&(((diff1 == 2) || (diff1 == -2)))) begin
    if((board[new_pos[1][2:0]][new_pos[0][2:0]] == empty)) begin
      if((turn == black)&&(board[pos[1][2:0]][pos[0][2:0]] ==black || (board[pos[1][2:0]][pos[0][2:0]]==k_black))) begin
        if(board[pos[1][2:0]][pos[0][2:0]]!=k_black) begin
          if((pos[1]<new_pos[1])&&((board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == k_red)||(board[((new_pos[1]+pos[1])/2)][(new_pos[0]+pos[0])/2] == red))) begin
            valid_move = 1'b1;
            king = 1'b0;
            empty_this[7:0] = (new_pos[0]+pos[0])/2;
            empty_this[15:8] = (new_pos[1]+pos[1])/2;
          end 
        end else if (((board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == k_red))||((board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2])==red)) begin
            valid_move = 1'b1;
            king = 1'b1;
            empty_this[7:0] = (new_pos[0]+pos[0])/2;
            empty_this[15:8] = (new_pos[1]+pos[1])/2;
        end 
      end else if ((turn == red)&&(board[pos[1][2:0]][pos[0][2:0]] == red || (board[pos[1][2:0]][pos[0][2:0]]==k_red))) begin
        if(board[pos[1][2:0]][pos[0][2:0]]!=k_red) begin
          if((pos[1]>new_pos[1])&&(board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == k_black)||(board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == black)) begin
            valid_move = 1'b1;
            king = 1'b0;
            empty_this[7:0] = (new_pos[0]+pos[0])/2;
            empty_this[15:8] = (new_pos[1]+pos[1])/2;
          end 
        end else if ((board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == k_black)||board[(new_pos[1]+pos[1])/2][(new_pos[0]+pos[0])/2] == black) begin
            valid_move = 1'b1;
            king = 1'b1;
            empty_this[7:0] = (new_pos[0]+pos[0])/2;
            empty_this[15:8] = (new_pos[1]+pos[1])/2;
        end 
      end 
    end 
  end else begin
    valid_move = 1'b0;
    empty_this[7:0] = 0;
    empty_this[15:8] = 0;
  end 
end 
  wire _unused_ok_ = &{clk, rst_n};

endmodule
