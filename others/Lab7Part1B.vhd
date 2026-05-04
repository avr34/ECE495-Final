library ieee; use ieee.std_logic_1164.all;
library lpm; use lpm.lpm_components.all;

entity Lab7Part1B is
port (clk, clear: in std_logic;
		 useqEnOut: out std_logic;
		 pcSeg1, pcSeg2: out std_logic_vector(6 downto 0);
		 ctrlSignals: out std_logic_vector(0 to 7));
end Lab7Part1B;


architecture structural of Lab7Part1B is

-- add component declaration of s26lab7_useq
	component s26lab7_useq
		generic (
			uROM_width: integer; 
			uROM_file: string
		);
		port (
			opcode:               in  std_logic_vector(3 downto 0);
			uop:                  out std_logic_vector(0 to 18); 
			debug_map_addr:       out std_logic_vector(8 downto 0);
			enable, clear, clock: in  std_logic
		);
	end component;

-- add component declaration for seven-segment decoder
	component BCD_Decoder
		port (
			in_bits:  in  std_logic_vector(3 downto 0);
			out_bits: out std_logic_vector(6 downto 0)
		);
	end component;

	signal useqEnable, useqClear: std_logic;
	signal uop: std_logic_vector(0 to 18);
	signal pcInc, pcLoad, pcClear: std_logic;
	signal pcOut: std_logic_vector(7 downto 0);
   signal debug_map_addr_sig: std_logic_vector(8 downto 0); 
begin
	delay: lpm_counter generic map(lpm_width=>2) port map(clock=>clk, cout=>useqEnable);
	useqClear <= clear;
	useqEnOut <= useqEnable;
	
	labelG: for i in 0 to 18 generate
		ctrlSignals(i) <= uop(i) and useqEnable;
	end generate;
	
	pcClear <= uop(0) and useqEnable;
	pcInc   <= uop(1) and useqEnable;
	pcLoad  <= uop(2) and useqEnable;
	
	-- add port map statement of s26lab7_useq, use the uROm Test file in the next slide
	U1: s26lab7_useq
		generic map (
			uROM_width => 28,
			uROM_file => "urom_final.mif"
		) 
		port map (
			opcode => "0011",
			uop => uop,
			debug_map_addr => debug_map_addr_sig, 
			enable => useqEnable,
			clear => useqClear,
			clock => clk
		); 

	-- add pc register, seven-segment display
	pc_register: lpm_counter
		generic map(lpm_width => 8)
		port map (
			clock  => clk,
			q      => pcOut,
			sclr   => pcClear,
			cnt_en => pcInc,
			sload  => pcLoad
		);
		
	disp1: BCD_Decoder
		port map (
			in_bits  => pcOut(3 downto 0),
			out_bits => pcSeg1
		);
	
	disp2: BCD_Decoder
		port map (
			in_bits  => pcOut(7 downto 4),
			out_bits => pcSeg2
		);

end structural;