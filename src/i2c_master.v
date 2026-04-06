
/*
IDLE
    SCL HIGH
    SDL HIGH
START
    SDL PULLED LOW WHILE SCL HIGH ON SCL/4
    SCL PULLOW LOW WHILE SCL ON 2/4
SLAVE CONTACT


SEND DATA

    7 BIT ADDRESS SENT OVER SDL
    TRANSITION HAPPENS BEFORE CLK EDGE
    8TH RW BIT SENT
    8 BITS OF DATA SENT MSB FIRST
    ACK BIT AT END
ACK
    9TH BIT
    0 = ACK
STOP
    FIRST SCL RETURNS HIGH
    THEN  SDA RETURNS HIGH

    SDA ONLY TRANSITIONS WHEN CLOCK LOW
    IF CLOCK HIGH WHEN TRANSITION THEN STOP
*/

module i2c_master(
    input clk,
    input tick,
    input reset,
    input [7:0] data,
    inout sda,
    input start,
    output scl
);
    localparam STATE_IDLE = 0;
    localparam STATE_START = 1;
    localparam STATE_SLAVE_CONTACT = 2;
    localparam STATE_ACK = 3;
    localparam STATE_SEND_DATA = 4;
    localparam STATE_STOP = 5;

    reg[2:0] state = 3'b0;
    reg[1:0] phase = 0;
    reg[2:0] bit_index = 3'b0;
    reg done = 1'b0;
    reg sda_oe = 1'b0;
    reg sda_out;
    reg scl = 1'b1;
    reg ack = 1'b1;
    wire sda_in;


    assign sda = (sda_oe) ? sda_out : 1'bz;
    assign sda_in = sda;  


    always @ (posedge clk)
    begin
        if(reset)
        begin
            state <= STATE_IDLE;
            phase <= 0;
            bit_index <= 3'b111;
            done <= 0;
        end 
        else if(tick) 
        begin
        phase <= phase + 1;
            case(state)
                STATE_IDLE:
                begin
                    scl <= 1;
                    sda_oe <= 0;
                    done <= 0;
                    if(start)
                    begin
                        phase <= 0;
                        bit_index <= 7;
                        sda_oe <= 1;
                        state <= STATE_START;
                    end
                end

                STATE_START:
                begin
                    if(phase == 0)
                    begin
                        sda_out <= 0;
                    end
                    else if(phase == 2)
                        scl <= 0;
                    else if(phase == 3)
                    begin
                        state <= STATE_SEND_DATA;
                    end    
                end
                
                STATE_SEND_DATA:
                begin
                    if(phase == 0)
                    begin
                        scl <= 0;
                        sda_out <= data[bit_index];
                    end
                    if(phase == 1 || phase == 2)
                        scl <= 1;
                    if(phase == 3)
                    begin
                        scl <= 0;
                        if(bit_index == 0)
                            state <= STATE_ACK;
                        else
                            bit_index <= bit_index - 1;
                    end
                end

                STATE_ACK:
                begin
                    if(phase == 0)
                    begin
                        scl <= 0;
                        sda_oe <= 0;
                    end
                    if(phase == 1)
                        scl <= 1;
                    if(phase == 2)
                        ack <= sda_in;
                    if(phase == 3)
                    begin
                        scl <= 0;
                        sda_oe <= 1;
                        sda_out <= 0;
                        state <= STATE_STOP;
                    end
                end

                STATE_STOP:
                begin
                    if(phase == 0)
                        scl <= 1;
                    if(phase == 2)
                    begin
                        sda_out <= 1;
                        done <= 1;
                    end
                    if(phase == 3)
                        state <= STATE_IDLE;
                end
            endcase    
        end
    end


                    




endmodule