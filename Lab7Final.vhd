-- Final CPU entity file thing. This file contains everything necessary for:
--   - The rest of the registers and flags.
--   - Handling the control signals (writing to mem bus, writing to registers,
--     memory, pushing/popping from stack etc.).
-- 
-- Notes:
--   - I've aliased the control signals to make it easier to refer to. However,
--     I'm still not too sure on how we will go about implementing them.
--     - In this example (https://github.com/acarcher/risc) the guy's control unit
--       just has a process which operates on rising edges, and then a switch case.
--   - 

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MainCPU is
	port (
		clk	: in  std_logic;
		rst	: in  std_logic;
		spHi, spLo         : out std_logic_vector(6 downto 0);
		R0Hi, R0Lo         : out std_logic_vector(6 downto 0);
		R1Hi, R1Lo         : out std_logic_vector(6 downto 0)
	);
end MainCPU;

architecture structural of MainCPU is

	-- Component declaration previous lab parts
	component Lab7Previous is
		port (
			clk, clear       : in std_logic;
			useqEnOut	     : out std_logic;
			pcSegHi, pcSegLo : out std_logic_vector(6 downto 0);
			ctrlSignals      : out std_logic_vector(0 to 18);
			marData	         : in std_logic_vector(7 downto 0);
		);
	end component;

	-- Add BCD Decoder component
	component BCD_Decoder
		port (
			in_bits  : in  std_logic_vector(3 downto 0);
			out_bits : out std_logic_vector(6 downto 0)
		);
	end component;

	-- Internal CPU Registers
	signal R0, R1 : std_logic_vector(7 downto 0);
	signal SP	  : std_logic_vector(7 downto 0);
	signal IR	  : std_logic_vector(7 downto 0);
	signal Z, V   : std_logic;
	
	-- Control and Data paths
	signal ctrl   : std_logic_vector(0 to 18);
	signal bus_A  : std_logic_vector(7 downto 0);
	signal useqEn : std_logic;

begin

	-- Instantiate your Sub-modules
	MemoryUnit: Lab7Previous
		port map (
			clk		    => clk,
			clear	    => rst,
			useqEnOut   => useqEn,
			pcSegHi	    => pcDispHi,
			pcSegLo	    => pcDispLo,
			ctrlSignals => ctrl,
			marData	    => bus_A		-- Send the bus to marData, instead of one register.
		);
	
	-- Aliasing all the control signals so that it's easier to keep track of.
	alias sig_pc_clr    : std_logic is ctrl(0);
	alias sig_pc_inc    : std_logic is ctrl(1);
	alias sig_pc_load   : std_logic is ctrl(2);
	alias sig_mdr_load  : std_logic is ctrl(3);
	alias sig_mdr_sel   : std_logic is ctrl(4);
	alias sig_r0_sel    : std_logic is ctrl(5);
	alias sig_mar_load  : std_logic is ctrl(6);
	alias sig_mar_sel   : std_logic is ctrl(7);
	alias sig_mem_we    : std_logic is ctrl(8);
	alias sig_add_en    : std_logic is ctrl(9);
	alias sig_xor_en    : std_logic is ctrl(10);
	alias sig_ir_load   : std_logic is ctrl(11);
	alias sig_z_load    : std_logic is ctrl(12);
	alias sig_v_load    : std_logic is ctrl(13);
	alias sig_cond      : std_logic is ctrl(14);
	alias sig_map       : std_logic is ctrl(15);
	alias sig_sp_load   : std_logic is ctrl(16);
	alias sig_sp_dec    : std_logic is ctrl(17);
	alias sig_sp_inc    : std_logic is ctrl(18);

	-- PROCESS: Register Management and ALU
	-- This handles R0, R1, SP, and Flag updates based on ctrl signals
	process(clk, rst)
	begin
		if rst = '1' then
			R0 <= (others => '0');
			R1 <= (others => '0');
			SP <= x"FF"; -- Stack usually starts at the end of memory
			Z  <= '0';
			V  <= '0';
		elsif rising_edge(clk) then
			if useqEn = '1' then
			
				-- TBD!!! This is similar to acarcher's implementation, and gemini
				-- gave me smth similar too.	
				
			end if;
		end if;
	end process;

end structural;
