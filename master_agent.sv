class master_agent extends uvm_agent;
    `uvm_component_utils (master_agent);
    uvm_sequencer #(master_sequence_item) m_sequencer;
    master_driver m_driver;
    monitor m_monitor;
    master_coverage m_coverage; //это класс, который внутри содержит покрытие
    virtual AXI_inf m_inf;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

    //создание объектов
   function void build_phase (uvm_phase phase);
        m_sequencer = uvm_sequencer#(master_sequence_item)::type_id::create("m_sequencer", this);
        m_driver = master_driver::type_id::create("m_driver", this);
        m_monitor = monitor::type_id::create("m_monitor", this);
        m_coverage = master_coverage::type_id::create("m_coverage", this);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "master_inf", m_inf) )//!!!!!!!!
            `uvm_fatal ("master_agent","master_monitor can't get configuration");
   endfunction

    //соединений объектов
    function void connect_phase (uvm_phase phase);
        m_driver.seq_item_port.connect(m_sequencer.seq_item_export);
        m_monitor.ap.connect(m_coverage.analysis_export);
   endfunction

     //прокидывание интерфейса в монитор
   function void end_of_elaboration_phase (uvm_phase phase);
     m_monitor.inf = this.m_inf; //!!!
   endfunction

endclass