class slave_driver extends uvm_driver #(slave_sequence_item);
    `uvm_component_utils (slave_driver);
    slave_sequence_item cmd; //command
    virtual AXI_inf s_inf;
    uvm_event reset_on, reset_off;
    uvm_analysis_port #(slave_sequence_item) ap;

    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

   //получение интерфейса
   function void build_phase (uvm_phase phase);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "slave_inf", s_inf) )//!!!!!!!!
            `uvm_fatal ("slave_driver", "driver_driver can't get configuration");
	ap = new("ap", this);
   endfunction

   function void connect_phase (uvm_phase phase);
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_on", reset_on) )//!!!!!!!!
            `uvm_fatal ("slave_driver", "driver_driver can't get event");
        if (!uvm_config_db #(uvm_event)::get(null, "*", "reset_off", reset_off) )//!!!!!!!!
            `uvm_fatal ("slave_driver", "driver_driver can't get event");
   endfunction

    task pre_reset_phase (uvm_phase phase);
        //одна установка - нединамичсекая фаза
        phase.raise_objection (this);
        `uvm_info ("DRIVER", "pre_reset_phase", UVM_HIGH);
        s_inf.tready <= 0;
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


   //рабочая фаза
	task main_phase (uvm_phase phase);
   forever begin
            //одновременное получение данных с секвенсора и установка их на интерфейс и ожидание собыития
            fork
                forever begin
                    seq_item_port.get_next_item(cmd); 
                    drive_slave(cmd);
		    ap.write(cmd);
                    @(posedge s_inf.clk );
                    seq_item_port.item_done();
                end
                begin  
                    reset_on.wait_trigger();
                end
            join_any
            //перешли сюда - значит пришел сброс
	    disable fork;
	    `uvm_info ("SLAVE DRIVER", "RESET", UVM_LOW);
	    seq_item_port.item_done();
            s_inf.tready <= 0;
            //ожидаем окончание сброса
            reset_off.wait_trigger();
        end
      endtask

    virtual task drive_slave (slave_sequence_item cmd);
        s_inf.tready <= cmd.tready;
    endtask

endclass