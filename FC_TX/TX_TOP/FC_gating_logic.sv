module fc_gating_logic#(
    parameter FIELD_SIZE_DATA = 12,
    parameter FIELD_SIZE_HDR = 8
)(
    input wire clk , rst_n , init_flag , dl_down , dl_up , running_time,
    input wire [FIELD_SIZE_HDR-1:0] ph_credit_limit,ph_ptlp_required_credits,ph_credit_consumed,
    nph_credit_limit,nph_ptlp_required_credits,nph_credit_consumed, ch_credit_limit,ch_ptlp_required_credits,ch_credit_consumed,
    

    input wire [FIELD_SIZE_DATA-1:0]pd_credit_limit,pd_ptlp_required_credits,pd_credit_consumed,
    npd_credit_limit,npd_ptlp_required_credits,npd_credit_consumed,cd_credit_limit,cd_ptlp_required_credits,cd_credit_consumed,

    input [7:0] type_of_ptlp,

    output reg send_ptlp

);

reg ph_send_ptlp , pd_send_ptlp , nph_send_ptlp, npd_send_ptlp , ch_send_ptlp , cd_send_ptlp;

typedef enum  { 
    DL_DOWN,INITIALIZATION,RUNNING_TIME
} states;

states ns , cs ;

always @(posedge clk or negedge rst_n) begin

    if (!rst_n)begin
        send_ptlp <=0;
        ph_send_ptlp<=0;
        pd_send_ptlp<=0;
        nph_send_ptlp<=0;
        npd_send_ptlp<=0;
        ch_send_ptlp<=0;
        cd_send_ptlp <=0;
        cs <= DL_DOWN;
    end

    else begin
        cs <=ns;
    end

end


always @(*) begin
    case(cs)
        DL_DOWN:begin
            if (dl_down&&init_flag) ns = INITIALIZATION;
            else ns = cs;
        end

        INITIALIZATION:begin
            if (dl_down && !init_flag) ns = DL_DOWN;
            else if (dl_up && running_time && !dl_down && !init_flag) ns = RUNNING_TIME;
            else ns = cs;
        end

        RUNNING_TIME:begin
            if (dl_down) ns = DL_DOWN;
            else ns = cs;
        end
        default: ns=DL_DOWN;
    endcase
end

always @(*) begin
    case(cs)

        RUNNING_TIME:begin

            ph_send_ptlp = check_credit_condition_8(ph_credit_limit,ph_credit_consumed,ph_ptlp_required_credits);
            pd_send_ptlp = check_credit_condition_12(pd_credit_limit,pd_credit_consumed,pd_ptlp_required_credits);
            nph_send_ptlp = check_credit_condition_8(nph_credit_limit,nph_credit_consumed,nph_ptlp_required_credits);
            npd_send_ptlp = check_credit_condition_12(npd_credit_limit,npd_credit_consumed,npd_ptlp_required_credits);
            ch_send_ptlp = check_credit_condition_8(ch_credit_limit,ch_credit_consumed,ch_ptlp_required_credits);
            cd_send_ptlp = check_credit_condition_12(cd_credit_limit,cd_credit_consumed,cd_ptlp_required_credits);

            casez(type_of_ptlp)
            8'b001_10000:begin
                send_ptlp = ph_send_ptlp;
            end
            8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_1000:begin
                send_ptlp = (ph_send_ptlp&pd_send_ptlp);
            end
            8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
                send_ptlp=nph_send_ptlp;
            end
            8'b0000_0011:begin
                send_ptlp=(nph_send_ptlp&npd_send_ptlp);
            end
            8'b000_01010,8'b000_01011:begin
                send_ptlp=ch_send_ptlp;
            end
            8'b010_01010,8'b010_01011:begin
                send_ptlp = (ch_send_ptlp&cd_send_ptlp);
            end
        endcase

            end

        default:begin
            send_ptlp = 0;
            ph_send_ptlp=0;
            pd_send_ptlp=0;
            nph_send_ptlp=0;
            npd_send_ptlp=0;
            ch_send_ptlp=0;
            cd_send_ptlp =0;
        end

    endcase
end


function check_credit_condition_8;
    parameter int FIELD_SIZE = 8;
    input [FIELD_SIZE-1:0] CL;
    input [FIELD_SIZE-1:0] CC;
    input [FIELD_SIZE-1:0] PTLP;

    reg [FIELD_SIZE:0] sum;                 // Extra bit to avoid overflow
    reg [FIELD_SIZE-1:0] diff_mod;
    reg [FIELD_SIZE-1:0] max_allowed;
    
    begin
        sum = CC + PTLP;

        // (CL - (CC + PTLP)) mod 2^FIELD_SIZE
        diff_mod = (CL - sum[FIELD_SIZE-1:0]) & ((1 << FIELD_SIZE) - 1);

        // 2^FIELD_SIZE / 2 = 1 << (FIELD_SIZE - 1)
        max_allowed = (1 << (FIELD_SIZE - 1));

        check_credit_condition_8 = (diff_mod <= max_allowed);
    end
endfunction


function check_credit_condition_12;
    parameter int FIELD_SIZE = 12;
    input [FIELD_SIZE-1:0] CL;
    input [FIELD_SIZE-1:0] CC;
    input [FIELD_SIZE-1:0] PTLP;

    reg [FIELD_SIZE:0] sum;                 // Extra bit to avoid overflow
    reg [FIELD_SIZE-1:0] diff_mod;
    reg [FIELD_SIZE-1:0] max_allowed;
    
    begin
        sum = CC + PTLP;

        // (CL - (CC + PTLP)) mod 2^FIELD_SIZE
        diff_mod = (CL - sum[FIELD_SIZE-1:0]) & ((1 << FIELD_SIZE) - 1);

        // 2^FIELD_SIZE / 2 = 1 << (FIELD_SIZE - 1)
        max_allowed = (1 << (FIELD_SIZE - 1));

        check_credit_condition_12 = (diff_mod <= max_allowed);
    end
endfunction

    
endmodule




//
// A purely combinational, synthesizable function to check credit availability.
// It determines if the credit limit (CL) can accommodate a new request (PTLP)
// given the credits already consumed (CC), using wraparound (modulo) arithmetic.
//
/*function logic check_credit_condition;
    // Define the bit-width as a parameter for scalability.
    // This must be a constant value for synthesis.
    parameter int FIELD_SIZE = 8;

    // --- Inputs ---
    input logic [FIELD_SIZE-1:0] CL;   // Credit Limit
    input logic [FIELD_SIZE-1:0] CC;   // Consumed Credits
    input logic [FIELD_SIZE-1:0] PTLP; // Pending Transaction Credits

    // --- Internal Logic ---
    logic [FIELD_SIZE:0]   total_consumed; // Use an extra bit to capture adder overflow
    logic [FIELD_SIZE-1:0] available_credit;
    logic [FIELD_SIZE-1:0] max_allowed_diff;

    // This function will be synthesized into a combinational logic circuit.
    begin
        // 1. Calculate the total credits that would be consumed.
        // This will be synthesized as a FIELD_SIZE-bit adder.
        total_consumed = CC + PTLP;

        // 2. Calculate the available credit space using modulo arithmetic.
        // This wraparound subtraction is standard in credit-based flow control.
        // It will be synthesized as a FIELD_SIZE-bit subtractor.
        available_credit = CL - total_consumed[FIELD_SIZE-1:0];

        // 3. Define the threshold. The available credit must be less than half
        // the total credit space to prevent confusion between full and empty.
        // This is a constant value, resolved during synthesis.
        max_allowed_diff = (1 << (FIELD_SIZE - 1));

        // 4. Perform the final check.
        // This will be synthesized as a FIELD_SIZE-bit comparator.
        return (available_credit <= max_allowed_diff);
    end
endfunction*/