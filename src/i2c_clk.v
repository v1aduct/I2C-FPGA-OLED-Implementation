module i2c_clk(
    input clk,
    input reset,
    output reg tick = 1'b0
);
    localparam I2C_TICK_FREQ = 400_000;
    localparam DIVIDER_VAL = 7'd67;

    reg [6:0] counter = 7'b0;

    always @ (posedge clk or posedge reset)
    begin
        if(reset) begin
            counter <= 7'b0;
            tick <= 1'b0;
        end
        else if(counter == DIVIDER_VAL) begin
            counter <= 7'b0;
            tick <= 1'b1;
        end
        else begin
            counter <= counter + 7'b1;
            tick <= 1'b0;
        end
    end
endmodule
