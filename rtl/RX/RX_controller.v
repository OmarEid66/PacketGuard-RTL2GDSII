module rx_controller (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [14:0] rx_link_in,
    input  wire [3:0]  calc_par,   
    output reg  [10:0] rx_data,
    output reg         rx_valid,     // 1-cycle pulse
    output reg         rx_error      // 1-cycle pulse
);

    localparam [10:0] HDR_DATA = 11'h7EB;
    localparam        RX_IDLE  = 1'b0,
                      RX_DATA  = 1'b1;

    reg state, next_state;

    reg [10:0] rx_data_nxt;
    reg        rx_valid_nxt;
    reg        rx_error_nxt;

    wire [10:0] link_data = rx_link_in[14:4];
    wire [3:0]  link_par  = rx_link_in[3:0];

    wire [3:0] syndrome  = calc_par ^ link_par;
    wire       word_err  = |syndrome;
    wire       hdr_match = (link_data == HDR_DATA);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= RX_IDLE;
        else        state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            RX_IDLE: if (hdr_match && !word_err) next_state = RX_DATA;
            RX_DATA: next_state = RX_IDLE;          // unconditional
            default: next_state = RX_IDLE;
        endcase
    end

    // Output logic
    always @(*) begin
        rx_data_nxt  = rx_data;      // default
        rx_valid_nxt = 1'b0;
        rx_error_nxt = 1'b0;
        case (state)
            RX_IDLE: begin
                if (hdr_match) begin
                    if (!word_err) rx_valid_nxt = 1'b1;
                    else           rx_error_nxt = 1'b1;
                end
            end
            RX_DATA: begin
                rx_data_nxt = link_data;
                if (!word_err) rx_valid_nxt = 1'b1;
                else           rx_error_nxt = 1'b1;
            end
            default: ;
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_data  <= 11'h000;
            rx_valid <= 1'b0;
            rx_error <= 1'b0;
        end else begin
            rx_data  <= rx_data_nxt;
            rx_valid <= rx_valid_nxt;
            rx_error <= rx_error_nxt;
        end
    end

endmodule