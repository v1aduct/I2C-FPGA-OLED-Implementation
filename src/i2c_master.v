module i2c_master(
    input clk,
    input tick,
    input reset,
    input [7:0] data,
    input is_data,
    inout sda,
    input start,
    output reg scl = 1'b1,
    output reg done = 1'b0,
    output reg ack = 1'b0
);

    localparam STATE_IDLE = 0;
    localparam STATE_START = 1;
    localparam STATE_SEND_DATA = 2;
    localparam STATE_ACK = 3;
    localparam STATE_STOP = 4;

    reg [2:0] state = 0;
    reg [1:0] phase = 0;
    reg [2:0] bit_index = 3'b111;
    
    reg [1:0] byte_count = 0;   
    reg [7:0] current_byte = 0; 
    
    reg sda_oe = 0;
    reg sda_out = 0;
    wire sda_in = sda;

    assign sda = (sda_oe) ? sda_out : 1'bz;

    always @ (posedge clk or posedge reset) begin
        if(reset) begin
            state <= STATE_IDLE;
            phase <= 0;
            bit_index <= 3'b111;
            done <= 0;
            scl <= 1;
            sda_oe <= 0;
            byte_count <= 0;
        end else if(tick) begin
            phase <= phase + 1'd1;
            case(state)
                STATE_IDLE: begin
                    scl <= 1;
                    sda_oe <= 0;
                    done <= 0;
                    if(start) begin
                        phase <= 0;
                        bit_index <= 7;
                        sda_oe <= 1;
                        byte_count <= 0;
                        current_byte <= 8'h78;
                        state <= STATE_START;
                    end
                end

                STATE_START: begin
                    if(phase == 0) sda_out <= 0;
                    if(phase == 2) scl <= 0;
                    if(phase == 3) state <= STATE_SEND_DATA;
                end
                
                STATE_SEND_DATA: begin
                    if(phase == 0) begin
                        scl <= 0;
                        sda_out <= current_byte[bit_index];
                    end
                    if(phase == 1 || phase == 2) scl <= 1;
                    if(phase == 3) begin
                        scl <= 0;
                        if(bit_index == 0) state <= STATE_ACK;
                        else bit_index <= bit_index - 1'd1;
                    end
                    
                end

                STATE_ACK: begin
                    if(phase == 0) begin scl <= 0; sda_oe <= 0; end
                    if(phase == 1) scl <= 1;
                    if(phase == 2) ack <= sda_in;
                    if(phase == 3) begin
                        scl <= 0;
                        sda_oe <= 1;
                        sda_out <= 0;
                        
                        
                    if (byte_count == 0) begin
                        byte_count <= 1;
                        
                        current_byte <= (is_data) ? 8'h40 : 8'h00; 
                        bit_index <= 7;
                        state <= STATE_SEND_DATA;
                    end else if (byte_count == 1) begin
                            byte_count <= 2;
                            current_byte <= data;  
                            bit_index <= 7;
                            state <= STATE_SEND_DATA;
                        end else begin
                            state <= STATE_STOP;  
                        end
                    end
                end

                STATE_STOP: begin
                    if(phase == 0) scl <= 1;
                    if(phase == 2) begin
                        sda_out <= 1;
                        done <= 1; 
                    end
                    if(phase == 3) state <= STATE_IDLE;
                end
            endcase    
        end
    end
endmodule
