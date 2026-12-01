module traffic_light_4way (
    input clk,
    input rst,
    output reg [2:0] N_light,
    output reg [2:0] S_light,
    output reg [2:0] E_light,
    output reg [2:0] W_light
);

    // State encoding
    parameter NS_G = 2'b00;
    parameter NS_Y = 2'b01;
    parameter EW_G = 2'b10;
    parameter EW_Y = 2'b11;

    // Light encoding
    parameter RED    = 3'b100;
    parameter GREEN  = 3'b010;
    parameter YELLOW = 3'b001;

    // Delays (100 MHz clock)
    parameter GREEN_DELAY  = 500_000_000; // 5 sec
    parameter YELLOW_DELAY = 200_000_000; // 2 sec

    reg [1:0] state;
    reg [28:0] counter;
    reg [28:0] delay_value;

    // FSM state transition
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state   <= NS_G;
            counter <= 0;
        end
        else if (counter < delay_value)
            counter <= counter + 1;
        else begin
            counter <= 0;
            case (state)
                NS_G: state <= NS_Y;
                NS_Y: state <= EW_G;
                EW_G: state <= EW_Y;
                EW_Y: state <= NS_G;
                default: state <= NS_G;
            endcase
        end
    end

    // Output logic (Moore FSM)
    always @(*) begin
        // Default
        N_light = RED;
        S_light = RED;
        E_light = RED;
        W_light = RED;

        case (state)
            NS_G: begin
                N_light = GREEN;
                S_light = GREEN;
                delay_value = GREEN_DELAY;
            end

            NS_Y: begin
                N_light = YELLOW;
                S_light = YELLOW;
                delay_value = YELLOW_DELAY;
            end

            EW_G: begin
                E_light = GREEN;
                W_light = GREEN;
                delay_value = GREEN_DELAY;
            end

            EW_Y: begin
                E_light = YELLOW;
                W_light = YELLOW;
                delay_value = YELLOW_DELAY;
            end

            default: begin
                N_light = RED;
                S_light = RED;
                E_light = RED;
                W_light = RED;
                delay_value = GREEN_DELAY;
            end
        endcase
    end

endmodule
