class master_coverage extends uvm_subscriber #(master_sequence_item); //базовый класс - для simple_test
    `uvm_component_utils(master_coverage);
    //объявление сигналов в транзакции 
    /*
    logic [31:0] tdata;
    logic tid;
    logic tlast;
    */
    master_sequence_item it;

   covergroup simple_cg;
        data: coverpoint it.tdata{
            bins b1[11] = {[0:10]};
            bins b2 = (10 => 10);
        }
        id: coverpoint it.tid{
            bins b1 [2] = {0, 1};
            bins b2 = {0} iff ( it.tdata == 0);
            illegal_bins ib1 = {1} iff (it.tdata==0);
        }
        last: coverpoint it.tlast{
            illegal_bins b1 = (1 => 1); 
        }

        idXdata: cross data, id {
            bins X1 = binsof(id) intersect {0};
        }
   endgroup

   function new (string name, uvm_component parent);
      super.new(name,parent);
      simple_cg = new();
   endfunction


   //покрытие должно фиксировать: 1) все принимаемые значения s_tdata 2) если s_tdata = 0, то s_tid =0, но не обязательно наоборот 
    function void write (master_sequence_item t);
        it = t;
        simple_cg.sample();
    endfunction
endclass
