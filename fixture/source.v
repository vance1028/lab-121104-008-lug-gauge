`timescale 1ns/1ps
module bench_source(input wire clk,reset,input wire [6:0] drive,input wire [23:0] data,
    output wire [7:0] flags,output wire [15:0] reading);
    reg [2:0] travel;
    reg [1:0] station, locked, requested;
    reg [1:0] gauge;
    reg [3:0] active_hole;
    reg [11:0] measured;
    reg released;
    assign flags={locked,station,gauge,(travel!=0),released};
    assign reading={active_hole,measured};
    always @(posedge clk) begin
        if(reset) begin travel<=0; station<=0; locked<=0; requested<=0; gauge<=0; active_hole<=0; measured<=0; released<=0; end
        else begin
            released<=0;
            if(drive[0] && !locked[1]) begin travel<=data[14:12]; requested<=data[16:15]; end
            else if(travel>1) travel<=travel-1'b1;
            else if(travel==1) begin travel<=0; station<=requested; end
            if(drive[1]) begin measured<=data[11:0]; active_hole<=data[20:17]; end
            if(drive[2] && travel==0 && gauge==0)
                locked<=station;
            if(drive[3] && !drive[5] && locked!=0) begin locked<=0; released<=1; end
            if(drive[4] && travel==0 && locked==station && locked!=0 && gauge==0) gauge<=data[22:21];
            if(drive[6] && !drive[5]) gauge<=0;
        end
    end
endmodule
