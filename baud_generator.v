module baud_generator(
	input clk, rst_n,
	input [31:0] BAUDIV,
	output reg tick);

	reg [9:0] counter;

	always @(posedge clk or negedge rst_n) 
	  begin
		if (!rst_n) 
		  begin 
			counter <= 0;
			tick <=0 ;
		  end

		else if(counter==BAUDIV)
		  begin
			counter <= 0;
			tick <=    1;
		  end

		else 
		  begin
			tick <=0 ;
			counter <= counter+1;
		  end
	  end

endmodule