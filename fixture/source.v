`timescale 1ns/1ps
module bench_source(
    input wire clk, input wire reset, input wire [6:0] drive,
    input wire [23:0] data,
    output wire [7:0] flags, output wire [15:0] reading
);

    reg [2:0] motion;
    reg [3:0] lock_id;
    reg [11:0] last_point;
    assign flags={lock_id,motion==0,drive[2:0]};
    assign reading={1'b0,motion,last_point};
    always @(posedge clk) begin
        if(reset) begin motion<=0; lock_id<=0; last_point<=0; end
        else begin
            if(drive[0]) motion<=data[14:12];
            else if(motion!=0) motion<=motion-1'b1;
            if(drive[1]) last_point<=data[11:0];
            if(drive[2] && motion==0) lock_id<=data[18:15];
        end
    end

endmodule
