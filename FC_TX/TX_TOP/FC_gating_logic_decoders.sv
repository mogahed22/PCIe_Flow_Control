module fc_gating_logic_decoders#(
    parameter REQUESTS_HEADER_CREDITS = 1,
    parameter REQUESTS_COMPLETIONS_CREDITS = 1,
    parameter DATA_CREDITS = 1,
    parameter CREDIT_LIMIT_WIDTH_DATA = 12, //8,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8 //8
)(
    input wire clk,rst_n,
    input wire init_flag , dl_down , dl_up , running_time,
    input wire [7:0] type_of_ptlp , type_of_ptlp_out,
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0] ph_credit_consumed,nph_credit_consumed,ch_credit_consumed,

    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_consumed,npd_credit_consumed,cd_credit_consumed,

    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0]ph_ptlp_required_credits,
    nph_ptlp_required_credits,
    ch_ptlp_required_credits,

    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pd_ptlp_required_credits,npd_ptlp_required_credits,cd_ptlp_required_credits
);

typedef enum  { 
    DL_DOWN,INITIALIZATION,RUNNING_TIME
} states;

states ns , cs ;

reg [7:0] ph_credit_consumed_reg,
    nph_credit_consumed_reg,
    ch_credit_consumed_reg;
    
reg [11:0]pd_credit_consumed_reg,npd_credit_consumed_reg,cd_credit_consumed_reg;

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)  begin 
        cs <= DL_DOWN;
        ph_credit_consumed_reg <=0;
        pd_credit_consumed_reg<=0;
        nph_credit_consumed_reg<=0;
        npd_credit_consumed_reg<=0;
        ch_credit_consumed_reg<=0;
        cd_credit_consumed_reg<=0;
    end
    else begin
        cs <=ns;
        if(cs==RUNNING_TIME)begin
            casez(type_of_ptlp_out)
                    8'b001_1000:begin
                        ph_credit_consumed_reg <= increment_with_wrab_hdr(ph_credit_consumed_reg);
                    end
                    8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10000:begin
                       ph_credit_consumed_reg <= increment_with_wrab_hdr(ph_credit_consumed_reg);
                       pd_credit_consumed_reg <= increment_with_wrab_data(pd_credit_consumed_reg);
                    end
                    8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
                       nph_credit_consumed_reg <= increment_with_wrab_hdr(nph_credit_consumed_reg);
                    end
                    8'b0000_0011:begin
                        nph_credit_consumed_reg <= increment_with_wrab_hdr(nph_credit_consumed_reg);
                        npd_credit_consumed_reg <= increment_with_wrab_data(npd_credit_consumed_reg);
                    end
                    8'b000_01010,8'b000_01011:begin
                        ch_credit_consumed_reg <= increment_with_wrab_hdr(ch_credit_consumed_reg);
                    end
                    8'b010_01010,8'b010_01011:begin
                        ch_credit_consumed_reg <= increment_with_wrab_hdr(ch_credit_consumed_reg);
                        cd_credit_consumed_reg <= increment_with_wrab_data(cd_credit_consumed_reg);
                    end
                endcase
        end
        else begin
            ph_credit_consumed_reg <=0;
            pd_credit_consumed_reg<=0;
            nph_credit_consumed_reg<=0;
            npd_credit_consumed_reg<=0;
            ch_credit_consumed_reg<=0;
            cd_credit_consumed_reg<=0;
        end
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
    

    ph_ptlp_required_credits  = 0;
    pd_ptlp_required_credits  = 0;
    nph_ptlp_required_credits = 0;
    npd_ptlp_required_credits = 0;
    ch_ptlp_required_credits  = 0;
    cd_ptlp_required_credits  = 0;

    case(cs)
    
    RUNNING_TIME:begin
        //ptlp credits reqired decoder
        casez(type_of_ptlp)
            8'b001_10000:begin
                ph_ptlp_required_credits = REQUESTS_HEADER_CREDITS;
            end
            8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10000:begin
                ph_ptlp_required_credits = REQUESTS_HEADER_CREDITS;
                pd_ptlp_required_credits = DATA_CREDITS;
            end
            8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
                nph_ptlp_required_credits = REQUESTS_HEADER_CREDITS;
            end
            8'b0000_0011:begin
                nph_ptlp_required_credits = REQUESTS_HEADER_CREDITS;
                npd_ptlp_required_credits = DATA_CREDITS;
            end
            8'b000_01010,8'b000_01011:begin
                ch_ptlp_required_credits = REQUESTS_COMPLETIONS_CREDITS;
            end
            8'b010_01010,8'b010_01011:begin
                ch_ptlp_required_credits = REQUESTS_COMPLETIONS_CREDITS;
                cd_ptlp_required_credits = DATA_CREDITS;
            end
        endcase
        //ptlp credit consumed decoder
        
    end
    default:begin
        ph_ptlp_required_credits=0;pd_ptlp_required_credits=0;
        nph_ptlp_required_credits=0;npd_ptlp_required_credits=0;
        ch_ptlp_required_credits=0;cd_ptlp_required_credits=0;
    end
    endcase
end

always @(posedge clk or negedge rst_n) begin
    if (!rst_n)begin
        ph_credit_consumed      <= 0;
        pd_credit_consumed      <= 0;
        nph_credit_consumed     <= 0;
        npd_credit_consumed     <= 0;
        ch_credit_consumed      <= 0;
        cd_credit_consumed      <= 0;
    end
    else begin
        if(cs==RUNNING_TIME)begin
            casez(type_of_ptlp_out)
                8'b001_1000:begin
                    ph_credit_consumed <= ph_credit_consumed_reg;
                end
                8'b010_00000,8'b011_00000,8'b010_00010,8'b010_00100,8'b010_00101,8'b011_10000:begin
                    ph_credit_consumed <= ph_credit_consumed_reg;
                    pd_credit_consumed <= pd_credit_consumed_reg;
                end
                8'b000_00000,8'b001_00000,8'b000_00001,8'b001_00001,8'b000_00010,8'b000_00100,8'b000_00101:begin
                    nph_credit_consumed <= nph_credit_consumed_reg;
                end
                8'b0000_0011:begin
                    nph_credit_consumed <= nph_credit_consumed_reg;
                    npd_credit_consumed <= npd_credit_consumed_reg;
                end
                8'b000_01010,8'b000_01011:begin
                    ch_credit_consumed <= ch_credit_consumed_reg;
                end
                8'b010_01010,8'b010_01011:begin
                    ch_credit_consumed <= ch_credit_consumed_reg;
                    cd_credit_consumed <= cd_credit_consumed_reg;
                end
                default :begin
                    ph_credit_consumed        <= 0;
                    pd_credit_consumed        <= 0;
                    nph_credit_consumed       <= 0;
                    npd_credit_consumed       <= 0;
                    ch_credit_consumed        <= 0;
                    cd_credit_consumed        <= 0;
                end
            endcase
        end
        else begin
            ph_credit_consumed      <= 0;
            pd_credit_consumed      <= 0;
            nph_credit_consumed     <= 0;
            npd_credit_consumed     <= 0;
            ch_credit_consumed      <= 0;
            cd_credit_consumed      <= 0;
        end
    end
    
end

function [CREDIT_LIMIT_WIDTH_HDR-1:0] increment_with_wrab_hdr;
    input [CREDIT_LIMIT_WIDTH_HDR-1:0] credit_consumed_reg;
    begin
        if(credit_consumed_reg == 255)
         increment_with_wrab_hdr = 1;
        else 
        increment_with_wrab_hdr  = credit_consumed_reg +1;
    end
    
endfunction

function [CREDIT_LIMIT_WIDTH_DATA-1:0] increment_with_wrab_data;
    input [CREDIT_LIMIT_WIDTH_DATA-1:0] credit_consumed_reg;
    begin
        if(credit_consumed_reg == 4095)
         increment_with_wrab_data = 1;
        else 
        increment_with_wrab_data  = credit_consumed_reg +1;
    end
    
endfunction

endmodule