`timescale 1ns/1ps
module testbench ();
import pow_pkg::*;
import uvm_pkg::*;
`include "uvm_macros.svh"

logic clk, aresetn;
AXI_inf master_inf (clk, aresetn); 
AXI_inf slave_inf (clk, aresetn);
pow DUT(
        .clk      ( clk                 ),
        .aresetn  ( aresetn             ),
        .s_tvalid ( master_inf.tvalid  ),
        .s_tready ( master_inf.tready  ),
        .s_tdata  ( master_inf.tdata   ),
        .s_tid    ( master_inf.tid     ),
        .s_tlast  ( master_inf.tlast   ),
        .m_tvalid ( slave_inf.tvalid   ),
        .m_tready ( slave_inf.tready   ),
        .m_tdata  ( slave_inf.tdata    ),
        .m_tid    ( slave_inf.tid      ),
        .m_tlast  ( slave_inf.tlast    )
    );

parameter clk_period = 10;

task reset_task();
    aresetn <= 0;
    #(4*clk_period);
    aresetn <= 1;
endtask

//тактовый сигнал
initial begin
    clk <= 0;
    forever begin
        #(clk_period/2);
        clk <= ~clk;
    end
end

//сигнал сброса в начале работы
initial begin
    //вначале работы - aresetn в x
    #clk_period;
    aresetn <= 1;
    #(clk_period);
    reset_task();
    #(200*clk_period);
    reset_task();
    
end

initial begin
    uvm_config_db #(virtual AXI_inf)::set(null, "*", "master_inf", master_inf);
    uvm_config_db #(virtual AXI_inf)::set(null, "*", "slave_inf", slave_inf);
    run_test("test_not_ready");
end

endmodule
