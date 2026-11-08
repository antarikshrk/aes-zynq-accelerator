class aes_file_seq extends uvm_sequence #(aes_seq_item);
    `uvm_object_utils(aes_file_seq)

    string vec_file = "../vectors/fips197_kat.txt";

    function new(string name = "aes_file_seq");
        super.new(name);
    endfunction

    task body();
        aes_seq_item item;
        bit [127:0] key, pt, ct;
        int fd, count;

        void'($value$plusargs("VEC_FILE=%s", vec_file));
        fd = $fopen(vec_file, "r");
        if (fd == 0)
            `uvm_fatal("FILE_SEQ", {"cannot open ", vec_file})

        while ($fscanf(fd, "%h %h %h\n", key, pt, ct) == 3) begin
            item = aes_seq_item::type_id::create("item");
            start_item(item);
            item.key       = key;
            item.plaintext = pt;
            item.gap       = 0;
            finish_item(item);
            count++;
        end
        $fclose(fd);
        `uvm_info("FILE_SEQ", $sformatf("sent %0d vectors from %s", count, vec_file), UVM_LOW)
    endtask
endclass


class aes_rand_seq extends uvm_sequence #(aes_seq_item);
    `uvm_object_utils(aes_rand_seq)

    int num_keys       = 5;
    int blocks_per_key = 50;

    function new(string name = "aes_rand_seq");
        super.new(name);
    endfunction

    task body();
        aes_seq_item item;
        bit [127:0] cur_key;

        repeat (num_keys) begin
            void'(std::randomize(cur_key));
            repeat (blocks_per_key) begin
                item = aes_seq_item::type_id::create("item");
                start_item(item);
                if (!item.randomize() with { key == cur_key; })
                    `uvm_fatal("RAND_SEQ", "randomize failed")
                finish_item(item);
            end
        end
        `uvm_info("RAND_SEQ", $sformatf("sent %0d random blocks", num_keys * blocks_per_key), UVM_LOW)
    endtask
endclass
