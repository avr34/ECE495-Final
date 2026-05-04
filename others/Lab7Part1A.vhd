library ieee; 
use ieee.std_logic_1164.all;
library lpm; 
use lpm.lpm_components.all;

entity Lab7Part1A is
    port (
        clk, clear: in std_logic;
        useqEnOut: out std_logic;
        ctrlSignals: out std_logic_vector(0 to 7)
    );
end Lab7Part1A;

architecture structural of Lab7Part1A is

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
    
    signal useqEnable, useqClear: std_logic;
    signal uop: std_logic_vector(0 to 7);
    signal debug_map_addr_sig: std_logic_vector(8 downto 0); 

begin
    delay: lpm_counter 
        generic map(lpm_width => 2) 
        port map(clock => clk, cout => useqEnable);

    useqClear <= clear;
    useqEnOut <= useqEnable;
    
    labelG: for i in 0 to 7 generate
        ctrlSignals(i) <= uop(i) and useqEnable;
    end generate;
    
    U1: s26lab7_useq
        generic map (
            uROM_width => 17,
            uROM_file => "urom_test_1a.mif"
        ) 
        port map (
            opcode => "0011",
            uop => uop,
            debug_map_addr => debug_map_addr_sig, 
            enable => useqEnable,
            clear => useqClear,
            clock => clk
        ); 

end structural;