module oled_manager(
    input clk,
    input reset,
    input done,
    input [7:0] rom_data,
    output reg [7:0] data = 0,
    output reg start = 0,
    output reg [10:0] rom_address = 0,
    output reg is_data = 0
);

    localparam STATE_IDLE       = 4'd0;
    localparam STATE_INIT_DELAY = 4'd1;
    localparam STATE_FETCH_CODE = 4'd2;
    localparam STATE_SEND       = 4'd3; 
    localparam STATE_WAIT_HIGH  = 4'd4;
    localparam STATE_WAIT_LOW   = 4'd5;
    localparam STATE_NEXT_CODE  = 4'd6;
    localparam STATE_DONE       = 4'd7;

    reg [3:0] state = 0;
    reg [20:0] timer = 0;

    always @ (posedge clk or posedge reset) begin
        if(reset) begin
            rom_address <= 5'd0;
            state       <= STATE_IDLE;
            timer       <= 21'd0;
            start       <= 1'b0;
            data        <= 8'h00;
        end else begin
            case(state)
                STATE_IDLE: state <= STATE_INIT_DELAY;

                STATE_INIT_DELAY: begin
                    if(timer == 21'h1FFFFF) state <= STATE_FETCH_CODE;
                    else timer <= timer + 1'b1;
                end

                STATE_FETCH_CODE: begin
                    data  <= rom_data; 
                    is_data <= (rom_address >= 11'd26) ? 1'b1: 1'b0;
                    state <= STATE_SEND;
                end

                STATE_SEND: begin
                    start <= 1'b1;
                    state <= STATE_WAIT_HIGH;
                end

                STATE_WAIT_HIGH: begin
                    if (done) begin
                        start <= 1'b0;
                        state <= STATE_WAIT_LOW;
                    end
                end

                STATE_WAIT_LOW: begin
                    if (!done) state <= STATE_NEXT_CODE;
                end

                STATE_NEXT_CODE: begin
                    if(rom_address == 11'd1050) begin 
                        state <= STATE_DONE;
                    end else begin
                        rom_address <= rom_address + 1'b1;
                        state       <= STATE_FETCH_CODE;
                    end
                end

                STATE_DONE: start <= 1'b0;
                default: state <= STATE_IDLE;
            endcase
        end
    end
endmodule