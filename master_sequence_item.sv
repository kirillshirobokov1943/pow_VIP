// хоть и называется master_sequence_item, но используется и для master, и для slave
class master_sequence_item extends uvm_sequence_item;
    `uvm_object_utils (master_sequence_item);
    rand logic tvalid; //valid формирует драйвер - здесь его е трогаем
    rand logic [31:0] tdata;
    rand logic tid;
    rand logic tlast;

    //переопредление конструктора
    function new(string name = "");
      super.new(name);
   endfunction

   //общие constraint
   constraint data { tdata inside {[0:10]}; 
                     tdata dist   {0:=10, [1:5] := 8, [6:10] :/ 8   };  
   }

   constraint tidd { (tdata == 0) -> (tid == 0) ; }
endclass

class master_sequence_item_delay extends master_sequence_item;
    `uvm_object_utils (master_sequence_item_delay);

    //переопредление конструктора
    function new(string name = "");
      super.new(name);
   endfunction 

    rand int delay;

    constraint del_in {
        delay inside {[0:7]};
        delay dist { 0 := 10, [1:7] :/ 20  };
    }

endclass