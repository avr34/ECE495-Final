library ieee;
use ieee.std_logic_1164.all;
library lpm;
use lpm.lpm_components.all;

entity lab7Part2 is
    port (
        clk, clear: in std_logic;
        useqEnOut: out std_logic;
        marData: in std_logic_vector(7 downto 0);
        marSegHi, marSegLo, mdrSegHi, mdrSegLo: out std_logic_vector(6 downto 0); 
        ctrlSignals: out std_logic_vector(0 to 7)
    );
end lab7Part2;

architecture structural of lab7Part2 is

    component s26lab7_useq
        generic (
            uROM_width: integer; 
            uROM_file: string
        );
        port (
            opcode: in std_logic_vector(3 downto 0);
            uop: out std_logic_vector(0 to 7); 
            debug_map_addr: out std_logic_vector(8 downto 0);
            enable, clear, clock: in std_logic
        );
    end component;

    component BCD_Decoder
        port (
            in_bits: in std_logic_vector(3 downto 0);
            out_bits: out std_logic_vector(6 downto 0)
        );
    end component;

    signal useqEnable, useqClear: std_logic;
    signal uop: std_logic_vector(0 to 7);
    signal debug_map_addr_sig : std_logic_vector(8 downto 0);
    signal marLoad, mdrLoad, memWE: std_logic;
    signal marOut, mdrOut, memOut : std_logic_vector(7 downto 0);

begin
    delay: lpm_counter generic map(lpm_width=>2) port map(clock=>clk, cout=>useqEnable);
    useqClear <= clear;
    useqEnOut <= useqEnable;

    labelG: for i in 0 to 7 generate
        ctrlSignals(i) <= uop(i) and useqEnable;
    end generate;

    marLoad <= uop(0) and useqEnable;
    mdrLoad <= uop(1) and useqEnable;
    memWE   <= uop(2) and useqEnable;

    -- Microsequencer
    U1: s26lab7_useq
        generic map (
            uROM_width => 17,
            uROM_file => "urom_test_2.mif"
        ) 
        port map (
            opcode => "0000",
            uop => uop,
            debug_map_addr => debug_map_addr_sig, 
            enable => useqEnable,
            clear => useqClear,
            clock => clk
        );

    -- MAR register
    MAR_REG: lpm_ff
        generic map(lpm_width => 8)
        port map(
            data => marData,
            q => marOut,
            enable => marLoad,
            clock => clk
        );
          
    -- RAM
    RAM_INST: lpm_ram_dq
        generic map(
            lpm_widthad => 8,
            lpm_width => 8,
            lpm_file => "ram_test_2.mif"
        )
        port map(
            address => marOut,
            data => mdrOut,
            we => memWE,
            inclock => clk,
            outclock => clk,
            q => memOut
        );

    -- MDR register 
    MDR_REG: lpm_ff
        generic map(lpm_width => 8)
        port map(
            data => memOut,
            q => mdrOut,
            enable => mdrLoad,
            clock => clk
        );

    -- Seven-segment displays
    dispMarLo: BCD_Decoder 
		port map(
			in_bits => marOut(3 downto 0), 
			out_bits => marSegLo
		);
		
    dispMarHi: BCD_Decoder 
		port map(
			in_bits => marOut(7 downto 4), 
			out_bits => marSegHi
		);
		
    dispMdrLo: BCD_Decoder 
		port map(
			in_bits => mdrOut(3 downto 0), 
			out_bits => mdrSegLo
		);
		
    dispMdrHi: BCD_Decoder 
		port map(
			in_bits => mdrOut(7 downto 4), 
			out_bits => mdrSegHi
		);

end structural;