class master_driver extends uvm_driver #(master_sequence_item);
    `uvm_component_utils (master_driver);
    master_sequence_item cmd; //command
    virtual AXI_inf m_inf;
    uvm_event reset_on, reset_off;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   //получение интерфейса
   function void build_phase (uvm_phase phase);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "master_inf", m_inf) )//!!!!!!!!
            `uvm_fatal ("MASTER_DRIVER", "master_driver can't get configuration");
   endfunction

   function void connect_phase (uvm_phase phase);
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_on", reset_on) )//!!!!!!!!
            `uvm_fatal ("master_driver", "driver_driver can't get event");
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_off", reset_off) )//!!!!!!!!
            `uvm_fatal ("master_driver", "driver_driver can't get event");
   endfunction

   // добавление фаз для обработки сброса: 1) pre_reset - установка vld в 0, (в начале теста, когда reset ещё не пришел, а также в средине теста, 
   // когда reset пришел и произошел прыжек в pre_reset)    2) reset - ожидания aresetn == 0;   3) post_reset - ожидания снятия aresetn ==1;  дальше main_phase 
   task pre_reset_phase (uvm_phase phase);
        //одна установка - нединамичсекая фаза
        `uvm_info ("DRIVER", "pre_reset_phase", UVM_HIGH);
        phase.raise_objection (this);
        m_inf.tvalid <= 0;
        phase.drop_objection (this);
   endtask

   task reset_phase (uvm_phase phase);
        //динамическая фаза - ожидаем сброс 
        phase.raise_objection (this);
        `uvm_info ("DRIVER", "reset_phase", UVM_HIGH);
        reset_on.wait_trigger(); 
        phase.drop_objection (this);
   endtask

    task post_reset_phase (uvm_phase phase);
        phase.raise_objection (this);
        `uvm_info ("DRIVER", "post_reset_phase_begin", UVM_HIGH);
        reset_off.wait_trigger();
        `uvm_info ("DRIVER", "post_reset_phase_end", UVM_HIGH);
        phase.drop_objection (this);
   endtask

    //фаза работы
        task main_phase (uvm_phase phase);
        forever begin
        fork
	    //если драйвер находится в ожидании при ыполнении задачи drive_master, то item_done не будет выполнено, а после 
	// ухода сброса выполнится ещё один get_next_item (get_next_item выполнен 2 раза подраяд без item_done)
	//если сброс приходит в промежутке между такотовыми передними фронами - та же ситуация
            forever begin 
                seq_item_port.get_next_item(cmd);
                drive_master(cmd);
                m_inf.tvalid <= 1;
                do begin
                   @(posedge m_inf.clk);
                end while(!m_inf.tready);  
                seq_item_port.item_done();
                m_inf.tvalid <= 0;
            end
            begin  
                reset_on.wait_trigger(); 
            end
        join_any
        //пришел сброс
	disable fork;
	`uvm_info ("MASTER DRIVER", "RESET", UVM_LOW);
	seq_item_port.item_done(); //завершение элемента послежовательности, чтобы get_next_item не вызывался дважды
        m_inf.tvalid <= 0;
        reset_off.wait_trigger();

        end
    endtask

    //установка сигналов на порты интерфейса (пока без задержек)
    virtual task drive_master(master_sequence_item cmd);
        m_inf.tdata <= cmd.tdata;
        m_inf.tid <= cmd.tid;
        m_inf.tlast <= cmd.tlast; 
    endtask

endclass

class master_driver_delay extends master_driver;
    `uvm_component_utils (master_driver_delay);

    //переопределение конструктора new();]
    function new (string name, uvm_component parent);
      super.new(name,parent);
    endfunction 

    virtual task drive_master (master_sequence_item cmd);
	master_sequence_item_delay cmd_delay;
	$cast(cmd_delay,cmd); 
        repeat (cmd_delay.delay) @(posedge m_inf.clk);
        super.drive_master(cmd);
    endtask

endclass