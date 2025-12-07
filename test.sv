//базовый класс - общий для всех классов теста
virtual class test_base extends uvm_test;
    //определяем элементы, одинаковые для всех тестов
    env env_h;
    uvm_sequencer#(master_sequence_item) master_sequencer;
    uvm_sequencer#(slave_sequence_item) slave_sequencer;
    virtual AXI_inf m_inf;

    //переопределение конструктора new();]
    function new (string name, uvm_component parent);
      super.new(name,parent);
    endfunction 

   //buld фаза - создание среды
   function void build_phase (uvm_phase phase);
        env_h = env::type_id::create("env_h", this);
 	//super.build_phase(phase);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "master_inf", m_inf)) //!!!!!!!!
            `uvm_fatal ("test_base","test_simple can't get configuration");
   endfunction

   //end_of_elaboration_phase - сохранение секвенсеров с агентов
   function void end_of_elaboration_phase (uvm_phase phase);
        env_h.set_report_verbosity_level_hier(UVM_HIGH);
        master_sequencer = env_h.master_agent_h.m_sequencer;
        slave_sequencer = env_h.slave_agent_h.s_sequencer;
   endfunction
endclass

//1) Простой тест: на вход подается 100 рандомизированных паетов длины 5 (s_tdata < 10, s_tid - rand, каждый пятый s_tlast - 1),
//                задержек между данными нет, со стороны slave всегда ready
class test_simple extends test_base;
    `uvm_component_utils (test_simple);
   function new(string name, uvm_component parent);
      super.new(name,parent);
   endfunction
   //запуск теста
   task main_phase (uvm_phase phase);
        master_sequence_simple m_seq;
        slave_sequence_simple s_seq;
        m_seq = master_sequence_simple::type_id::create("m_seq", this);
        s_seq = slave_sequence_simple::type_id::create("s_seq", this);
        phase.raise_objection(this);
        //запуск последоcвательностей только после сброса
        fork
            m_seq.start(master_sequencer);
            s_seq.start(slave_sequencer);
            timeout (20_000);
        join_any
        phase.drop_objection(this);
   endtask

   virtual task timeout (int num);
        repeat (num) @(posedge m_inf.clk);
        `uvm_error ("TEST", "TIMEOUT");
   endtask

endclass

class test_slave_random extends test_simple;
    `uvm_component_utils (test_slave_random);

    //переопределение конструктора new();]
    function new (string name, uvm_component parent);
      super.new(name,parent);
    endfunction 

    function void build_phase (uvm_phase phase);
        //тот же метод строительства, но с переопределением типа последовательности для слейва
        slave_sequence_simple::type_id::set_type_override (slave_sequence_random::get_type());
        super.build_phase(phase);
    endfunction

endclass

class test_delay extends test_slave_random;
    `uvm_component_utils (test_delay);

    //переопределение конструктора new();]
    function new (string name, uvm_component parent);
      super.new(name,parent);
    endfunction 

    function void build_phase (uvm_phase phase);
        //тот же метод строительства, но с переопределением типа транзакции мастера и драйвера 
                  	master_sequence_item::type_id::set_type_override(master_sequence_item_delay::get_type());
        master_driver::type_id::set_type_override(master_driver_delay::get_type());
        super.build_phase(phase);
    endfunction

endclass

class test_not_ready extends test_delay;
    `uvm_component_utils (test_not_ready);

    //переопределение конструктора new();]
    function new (string name, uvm_component parent);
      super.new(name,parent);
    endfunction 

    function void build_phase (uvm_phase phase);
        //делаем двойное переопредление: slave_sequecne_not_ready -> slave_sequence_random -> slave_sequence_simple
        slave_sequence_random::type_id::set_type_override (slave_sequecne_not_ready::get_type); 
        super.build_phase(phase);
    endfunction

endclass