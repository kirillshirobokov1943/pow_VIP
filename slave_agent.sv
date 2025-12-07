class slave_agent extends uvm_agent;
    `uvm_component_utils (slave_agent);
    uvm_sequencer #(slave_sequence_item) s_sequencer;
    slave_driver s_driver;
    monitor s_monitor;
    slave_coverage s_coverage;
    virtual AXI_inf s_inf;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   //создание объектов
   function void build_phase (uvm_phase phase);
        s_sequencer =  new("s_sequener",this);
        s_driver = slave_driver::type_id::create("s_driver", this);
        s_monitor = monitor::type_id::create("s_monitor", this);
        s_coverage = slave_coverage::type_id::create("s_coverage", this);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "slave_inf", s_inf) )//!!!!!!!!
            `uvm_fatal ("slave_agent","master_monitor can't get configuration");
   endfunction

   //соединение
   function void connect_phase (uvm_phase phase);
        s_driver.seq_item_port.connect(s_sequencer.seq_item_export);
        s_driver.ap.connect(s_coverage.analysis_export);
   endfunction

   //прокидывание интерфейса в монитор
   function void end_of_elaboration_phase (uvm_phase phase);
     s_monitor.inf = this.s_inf; //!!!
   endfunction


endclass
