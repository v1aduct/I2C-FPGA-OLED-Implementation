module top(
    input clk,
    input reset,
    output scl,
    inout sda
);

    wire sys_reset = !reset;
    wire tick, start, done, ack, is_data;
    wire [7:0] data;
    wire [10:0] address;
    wire [7:0] rom_data_out;

    i2c_clk tick_gen(
        .clk(clk),
        .reset(sys_reset),
        .tick(tick)
    );

    oled_rom rom (
        .addr(address),
        .data(rom_data_out)
    );

    oled_manager manager(
        .clk(clk),
        .reset(sys_reset),
        .done(done),
        .rom_data(rom_data_out),
        .data(data),
        .start(start),
        .rom_address(address),
        .is_data(is_data)
    );

    i2c_master master(
        .clk(clk),
        .tick(tick),
        .reset(sys_reset),
        .data(data),
        .sda(sda),
        .start(start),
        .scl(scl),
        .done(done),
        .ack(ack),
        .is_data(is_data)
    );


endmodule