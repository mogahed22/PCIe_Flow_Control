module credit_limit_controller #(
    parameter CREDIT_LIMIT_WIDTH_DATA = 12 ,//8,
    parameter CREDIT_LIMIT_WIDTH_HDR = 8 //8
)(
    input wire init_flag,clk,dl_down,dl_up,running_time ,rst_n,
    input wire [CREDIT_LIMIT_WIDTH_HDR-1:0] ph_credit_limit_dl,nph_credit_limit_dl,ch_credit_limit_dl,
    input wire [CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_limit_dl,npd_credit_limit_dl,cd_credit_limit_dl,
    output reg [CREDIT_LIMIT_WIDTH_HDR-1:0] ph_credit_limit_out,nph_credit_limit_out,ch_credit_limit_out,
    output reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_limit_out,npd_credit_limit_out,cd_credit_limit_out,
    output reg exit_fc_init1
);

typedef enum  { 
    DL_DOWN,INITIALIZATION,RUNNING_TIME
} states;

states cs , ns ;
reg[1:0] counter ;
reg [CREDIT_LIMIT_WIDTH_HDR-1:0]ph_credit_limit_reg,nph_credit_limit_reg,ch_credit_limit_reg;
reg [CREDIT_LIMIT_WIDTH_DATA-1:0]pd_credit_limit_reg,npd_credit_limit_reg,cd_credit_limit_reg;

always @(posedge clk or negedge rst_n) begin
    
    if(!rst_n )begin 
        cs <= DL_DOWN;
        counter <=0;
        ph_credit_limit_reg<=0;pd_credit_limit_reg<=0;nph_credit_limit_reg<=0;
        npd_credit_limit_reg<=0;ch_credit_limit_reg<=0;cd_credit_limit_reg<=0;
    end


    else begin 
        cs <= ns; 

        if(cs==INITIALIZATION)begin

            if(counter == 0)begin
                ph_credit_limit_reg <= ph_credit_limit_dl;
                pd_credit_limit_reg <= pd_credit_limit_dl;
                nph_credit_limit_reg <= nph_credit_limit_dl;
                npd_credit_limit_reg <= npd_credit_limit_dl;
                ch_credit_limit_reg <= ch_credit_limit_dl;
                cd_credit_limit_reg <= cd_credit_limit_dl;
                counter <=1;
                end

            else begin

                if (
                    (ph_credit_limit_reg == ph_credit_limit_dl)&&
                    (npd_credit_limit_reg == npd_credit_limit_dl)&&
                    (pd_credit_limit_reg == pd_credit_limit_dl)&&
                    (nph_credit_limit_reg == nph_credit_limit_dl)&&
                    (ch_credit_limit_reg == ch_credit_limit_dl)&&
                    (cd_credit_limit_reg == cd_credit_limit_dl)
                ) begin                 
                    counter <= counter+1;
                    if (counter == 3) counter <= 0; 
                    end
                
                else begin
                    ph_credit_limit_reg <= ph_credit_limit_dl;
                    pd_credit_limit_reg <= pd_credit_limit_dl;
                    nph_credit_limit_reg <= nph_credit_limit_dl;
                    npd_credit_limit_reg <= npd_credit_limit_dl;
                    ch_credit_limit_reg <= ch_credit_limit_dl;
                    cd_credit_limit_reg <= cd_credit_limit_dl;
                    counter <=1;
                end
        end
    end
end

    
end




always @(*) begin
    case (cs)

        DL_DOWN:begin
            if (dl_down&&init_flag) ns = INITIALIZATION;
            else ns = cs;
        end

        INITIALIZATION:begin
            if(dl_up&&running_time && !dl_down && !init_flag) ns = RUNNING_TIME;
            else if (dl_down && !init_flag) ns = DL_DOWN;
            else ns =cs;
        end

        RUNNING_TIME:begin
            if(dl_down) ns = DL_DOWN;
            else ns = cs;
        end
        default:ns = DL_DOWN;
    endcase
end




always @(* ) begin
    case (cs)
        DL_DOWN:begin
            ph_credit_limit_out=0;pd_credit_limit_out=0;nph_credit_limit_out=0;npd_credit_limit_out=0;
            ch_credit_limit_out=0;cd_credit_limit_out=0;
            exit_fc_init1 = 0;
        end

        INITIALIZATION:begin
            if (counter == 3)begin
                ph_credit_limit_out = ph_credit_limit_reg;
                pd_credit_limit_out = pd_credit_limit_reg;
                nph_credit_limit_out = nph_credit_limit_reg;
                npd_credit_limit_out = npd_credit_limit_reg;
                ch_credit_limit_out = ch_credit_limit_reg;
                cd_credit_limit_out = cd_credit_limit_reg;
                exit_fc_init1 =1;
            end
            else begin
                ph_credit_limit_out = 0;
                pd_credit_limit_out = 0;
                nph_credit_limit_out = 0;
                npd_credit_limit_out = 0;
                ch_credit_limit_out = 0;
                cd_credit_limit_out = 0;
                exit_fc_init1 =0;
            end
        end

        RUNNING_TIME:begin
            ph_credit_limit_out = ph_credit_limit_dl;
            pd_credit_limit_out = pd_credit_limit_dl;
            nph_credit_limit_out = nph_credit_limit_dl;
            npd_credit_limit_out = npd_credit_limit_dl;
            ch_credit_limit_out = ch_credit_limit_dl;
            cd_credit_limit_out = cd_credit_limit_dl;
        end
    endcase

end
endmodule