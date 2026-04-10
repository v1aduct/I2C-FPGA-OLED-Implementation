module oled_rom (
    input  [10:0] addr,
    output reg [7:0] data
);

    reg [7:0] mem [0:2047]; 

    initial begin
        $readmemh("fatbastard.hex", mem);
    end


    always @(*) begin
        data = mem[addr];
    end

endmodule