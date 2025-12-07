class scoreboard extends uvm_subscriber #(master_sequence_item);
    `uvm_component_utils (scoreboard);
    master_sequence_item m_cmd;
    uvm_tlm_analysis_fifo #(master_sequence_item) tlm_fifo;
    uvm_event reset_on, reset_off;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   //создание fifo
   function void build_phase (uvm_phase phase);
        tlm_fifo  = new("tlm_fifo",this);
   endfunction

   function void connect_phase (uvm_phase phase);
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_on", reset_on) )//!!!!!!!!
            `uvm_fatal ("SCOREBOARD", "SCOREBOARD can't get event");
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_off", reset_off) )//!!!!!!!!
            `uvm_fatal ("SCOREBOARD", "SCOREBOARD can't get event");
   endfunction

   task main_phase (uvm_phase phase);
        //ожидание сброса и очистка fifo
        forever begin
            reset_on.wait_trigger();
            fifo_clean();
            reset_off.wait_trigger();
        end
   endtask

   virtual task fifo_clean ();
        while (tlm_fifo.try_get(m_cmd)) begin
            do_nothing();
        end
   endtask

    task do_nothing();
    endtask
   //метод write, который вызывается при получении даннных с slave_monitor

     function void write (master_sequence_item t);
        if (!tlm_fifo.try_get(m_cmd)) `uvm_error("SCOREBOARD", "scoreboard can't get m_cmd from tlm_fifo");
/*
	string s;
	s = $sformatf("Incorrect data: expected: %d %d %d, got: %d %d %d",
                   m_cmd.tdata^^5, m_cmd.tid, m_cmd.tlast,
                   t.tdata, t.tid, t.tlast);
*/
        if (!checking(m_cmd, t)) `uvm_error ("SCOREBOARD", $sformatf ("Incorrect data: expected: m_tdata = %0d; m_tid = %b; m_tlast = %b;   got: m_tdata = %0d; m_tid = %b; m_tlast = %b;  ", (m_cmd.tdata**5), m_cmd.tid, m_cmd.tlast, t.tdata, t.tid, t.tlast));
                                   
   endfunction

/*
function void write(uvm_object t);
   super.write(t);
endfunction
*/
   virtual function bit checking (master_sequence_item mm_cmd, master_sequence_item ss_cmd);
        return ( (mm_cmd.tdata**5 == ss_cmd.tdata) & (mm_cmd.tid == ss_cmd.tid) & (mm_cmd.tlast == ss_cmd.tlast) );
        // можно через compare: 
   endfunction
endclass