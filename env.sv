class env extends uvm_env;
    `uvm_component_utils (env);
    //объявление компонетов иерархии ниже
    reset_monitor reset_monitor_h;
    master_agent master_agent_h;
    slave_agent slave_agent_h;
    scoreboard scoreboard_h;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   //создание иерархии
   function void build_phase (uvm_phase phase);
        reset_monitor_h = reset_monitor::type_id::create("reset_monitor_h", this);
        master_agent_h = master_agent::type_id::create("master_agent_h", this);
        slave_agent_h = slave_agent::type_id::create("slave_agent_h", this);
        scoreboard_h = scoreboard::type_id::create("scoreboard_h", this);   //!!!! в коде 23 главы create("scoreboard", this);  (без _h)
   endfunction

   //соединение компонентов
   function void connect_phase (uvm_phase phase);
        master_agent_h.m_monitor.ap.connect(scoreboard_h.tlm_fifo.analysis_export);
        slave_agent_h.s_monitor.ap.connect(scoreboard_h.analysis_export);
   endfunction

endclass
