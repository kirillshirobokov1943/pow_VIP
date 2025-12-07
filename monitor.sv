class monitor extends uvm_monitor;  //общиймонитор для мастера и слейва
    `uvm_component_utils (monitor);
    uvm_analysis_port #(master_sequence_item) ap;
    master_sequence_item cmd; //command
    virtual AXI_inf inf; 


    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   // создание порта
   function void build_phase (uvm_phase phase);
        ap  = new("ap",this);
   endfunction

   task main_phase (uvm_phase phase);
        forever begin
            if (inf.tvalid && inf.tready) begin
               cmd = new();
               cmd.tdata = inf.tdata; 
               cmd.tlast = inf.tlast;
               cmd.tid = inf.tid;
               ap.write(cmd);
            end
            @(posedge inf.clk);
        end
   endtask
endclass
