-- Previous parts of Lab7. This file contains everything necessary for:
--   - PC register. Outputs are suited for display on 7seg, also has clk
--     and clear inputs. PC is only ever incremented or loaded with MDR
--     so I haven't included it as an input signal.
--   - MAR and MDR registers. Outputs are also suited for display on 7seg,
--     has load and mux-sel internal signals.
--
-- In essence, it has the PC, MAR, MDR, and microsequencer. The actual logic
-- (ie, what to do with control signals) will go in the other entity, in which
-- this is a component.

library ieee; use ieee.std_logic_1164.all;
library lpm; use lpm.lpm_components.all;

entity Lab7Previous is
port (
	-- From Part1B; stuff for PC
	clk, clear: in std_logic;
	useqEnOut: out std_logic;
	pcSegHi, pcSegLo: out std_logic_vector(6 downto 0);
	ctrlSignals: out std_logic_vector(0 to 18);
	
	-- From PartB; stuff for MAR and MDR
	marData: in std_logic_vector(7 downto 0);
	-- marSegHi, marSegLo, mdrSegHi, mdrSegLo: out std_logic_vector(6 downto 0)
	
	-- Additional stuffs
	-- pcLoadValue: in std_logic_vector(7 downto 0)
);
end Lab7Previous;

architecture structural of Lab7Previous is

	-- Use component s26lab7_useq as uSequencer
	component s26lab7_useq
		generic (
			uROM_width: integer; 
			uROM_file: string
		);
		port (
			opcode				 : in  std_logic_vector(3 downto 0);
			uop					 : out std_logic_vector(0 to 18); 
			debug_map_addr		 : out std_logic_vector(8 downto 0);
			enable, clear, clock : in  std_logic
		);
	end component;
	
	-- Add BCD Decoder component
	component BCD_Decoder
		port (
			in_bits  : in  std_logic_vector(3 downto 0);
			out_bits : out std_logic_vector(6 downto 0)
		);
	end component;
	
	-- Internal signals
	signal useqEnable, useqClear: std_logic;
	signal uop: std_logic_vector(0 to 18);
	signal debug_map_addr_sig: std_logic_vector(8 downto 0); 
	
	signal pcInc, pcLoad, pcClear: std_logic;
	signal pcOut: std_logic_vector(7 downto 0);
	
	signal marLoad, marMuxSel, mdrLoad, mdrMuxSel, memWE: std_logic;
	signal marOut, mdrOut, memOut : std_logic_vector(7 downto 0);

begin
	
	-- Slowed clock
	delay: lpm_counter generic map(lpm_width=>2) port map(clock=>clk, cout=>useqEnable);
	useqClear <= clear;
	useqEnOut <= useqEnable;
	
	-- Generate synchronous ctrl signals
	labelG: for i in 0 to 18 generate
		ctrlSignals(i) <= uop(i) and useqEnable;
	end generate;
	
	-- Load internal signals from uop
	pcClear <= uop(0) and useqEnable;
	pcInc   <= uop(1) and useqEnable;
	pcLoad  <= uop(2) and useqEnable;
	
	mdrLoad   <= uop(3) and useqEnable;
	mdrMuxSel <= uop(4) and useqEnable;
	marLoad   <= uop(6) and useqEnable;
	marMuxSel <= uop(7) and useqEnable;
	
	memWE	  <= uop(8) and useqEnable;
	
	-- Load uSequencer from s26lab7_useq component, and mif file
	U1: s26lab7_useq
		generic map (
			uROM_width => 27,								-- 19 ctrl signals + next address
			uROM_file => "urom_final.mif"				-- TODO Final uSequencer mif file
		) 
		port map (
			opcode 			=> mdrOut(7 downto 4),				-- This is used for MAP (fetch). When MDR holds an instruction
			uop 			=> uop,
			debug_map_addr 	=> debug_map_addr_sig, 
			enable 			=> useqEnable,
			clear 			=> useqClear,
			clock 			=> clk
		); 
		
	-- PC register
	pc_register: lpm_counter
		generic map(lpm_width => 8)
		port map (
			clock	=> clk,
			q	  	=> pcOut,
			sclr   	=> pcClear,
			cnt_en 	=> pcInc,
			sload  	=> pcLoad,
			data   	=> mdrOut								-- This is for when MDR holds an address, before a jump instruction
		);
		
	-- MAR register
    MAR_REG: lpm_ff
        generic map(lpm_width => 8)
        port map(
            data 	=> marData,
            q 		=> marOut,
            enable	=> marLoad,
            clock 	=> clk
        );

    -- MDR register 
    MDR_REG: lpm_ff
        generic map(lpm_width => 8)
        port map(
            data 	=> memOut,
            q 		=> mdrOut,
            enable 	=> mdrLoad,
            clock 	=> clk
        );
          
    -- RAM
    RAM_INST: lpm_ram_dq
        generic map(
            lpm_widthad	=> 8,
            lpm_width 	=> 8,
            lpm_file 	=> "ram_test_2.mif"			-- Put test mif here!
        )
        port map(
            address 	=> marOut,
            data 		=> mdrOut,
            we 			=> memWE,
            inclock 	=> clk,
            outclock	=> clk,
            q 			=> memOut
        );

end structural;
