class reset_monitor extends uvm_component;
    //детектирует сигнал сброса посреди выполнения программы (в начале для сигнала сброса используются фазы)
    `uvm_component_utils (reset_monitor);

    virtual AXI_inf inf;
    uvm_event reset_on, reset_off;
    //переопредление конструктора
    function new (string name, uvm_component parent);
      super.new(name,parent);
   endfunction

    function void build_phase (uvm_phase phase);
        if (!uvm_config_db #(virtual AXI_inf)::get(null, "*", "master_inf", inf) )//!!!!!!!!
            `uvm_fatal ("master_agent","master_monitor can't get configuration");
        reset_on = new();
        reset_off = new();
        //отпрака событий в конфигурационную базу
        uvm_config_db #(uvm_event)::set(null, "*", "reset_on", reset_on);
        uvm_config_db #(uvm_event)::set(null, "*", "reset_off", reset_off);
   endfunction

   task reset_phase (uvm_phase phase);
        //динамическая фаза - ожидаем сброс 
        wait (~inf.aresetn);
        reset_on.trigger();
   endtask

    task post_reset_phase (uvm_phase phase);
        wait (inf.aresetn);
        reset_off.trigger();
   endtask

   task main_phase (uvm_phase phase);   //!!!!!
        // по приходу в фазу main aresetn == 1
        forever begin
            wait (~inf.aresetn);
            reset_on.trigger();
            wait (inf.aresetn);
            reset_off.trigger();
        end
   endtask
endclass