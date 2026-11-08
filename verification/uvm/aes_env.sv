class aes_env extends uvm_env;
    `uvm_component_utils(aes_env)

    aes_agent      agent;
    aes_scoreboard sb;
    aes_coverage   cov;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent = aes_agent::type_id::create("agent", this);
        sb    = aes_scoreboard::type_id::create("sb", this);
        cov   = aes_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        agent.mon.in_ap.connect(sb.in_imp);
        agent.mon.out_ap.connect(sb.out_imp);
        agent.mon.in_ap.connect(cov.analysis_export);
    endfunction
endclass
