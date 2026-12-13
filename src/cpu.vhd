--------------------------------------------------------------------------------
--! @file
--! @brief Central Processing Unit
--! @author Lukas Meysel
--! @date 2019-2025
--! @copyright MIT LICENSE
--------------------------------------------------------------------------------

--! use ieee library.

library ieee;
  --! use std_logic_1164 for std_logic and std_logic_vector.
  use ieee.std_logic_1164.all;
  --! use std_ for arithmetic operations with std_logic.
  use ieee.std_logic_unsigned.all;
  --! use numeric_std for unsigned.
  use ieee.numeric_std.all;
  --! use types library
  use work.cpu_types.all;

--! CPU Interface.
--! @image html cpu.svg

entity cpu is
  port (
    clk        : in    std_logic;                    --! Clock Input.
    rst        : in    std_logic;                    --! Reset Input.
    test       : in    std_logic;                    --! Test Input.
    test_instr : in    std_logic_vector(31 downto 0) --! Test Instruction Input.
  );
end entity cpu;

--! @brief Central Processing Unit Implementation.
--! @details The CPU is a simple RISC-V Processor with 32 Registers, a Program Counter,
--! a Read Only Memory, a Random Access Memory, an ALU, an ALU Control, a Branch Compare,
--! an Immediate Generator and a Control Unit.

architecture behaviour of cpu is

  signal pc_en                : std_logic;                     --! Program Counter Enable.
  signal pc_ld                : std_logic;                     --! Program Counter Load.
  signal pc_in                : std_logic_vector(31 downto 0); --! Program Counter Input Data.
  signal pc_out               : std_logic_vector(31 downto 0); --! Program Counter Output.
  signal rom_instr            : std_logic_vector(31 downto 0); --! ROM Instruction Output
  signal cpu_instr            : std_logic_vector(31 downto 0); --! CPU Instruction Input
  signal reg_r_data1          : std_logic_vector(31 downto 0); --! Register Read Data 1 Output
  signal reg_r_data2          : std_logic_vector(31 downto 0); --! Register Read Data 2 Output
  signal ctrl_branch          : std_logic;                     --! Control Branch Output
  signal ctrl_imm_in          : std_logic;                     --! Control Immediate In Output
  signal ctrl_jump            : std_logic;                     --! Control Jump Ouput
  signal ctrl_mem_read        : std_logic;                     --! Control Read RAM Output
  signal ctrl_mem_to_reg      : std_logic;                     --! Control Loud RAM to Register Output
  signal ctrl_mem_write       : std_logic;                     --! Control RAM Write Output
  signal ctrl_alu_src         : std_logic;                     --! Control ALU Source Output
  signal ctrl_reg_write       : std_logic;                     --! Control Register Write Output
  signal ctrl_alu_op          : alu_op_enum;                   --! Control ALU Operation Output
  signal ctrl_pc_imm          : std_logic;                     --! Control Program Counter Immediate
  signal alu_ctrl_alu_instr   : alu_instr_enum;                --! ALU Control Instruction Output
  signal alu_out              : std_logic_vector(31 downto 0); --! ALU Output
  signal alu_z_flag           : std_logic;                     --! ALU Zero Flag Output
  signal ram_out              : std_logic_vector(31 downto 0); --! RAM Output
  signal imm_gen_input        : std_logic_vector(31 downto 0); --! Immediate Generation Input
  signal imm_gen_output       : std_logic_vector(63 downto 0); --! Immediate Generation Output
  signal branch_cmp_branch    : std_logic;                     --! Branch Compare Output
  signal cpu_alu_src_data     : std_logic_vector(31 downto 0); --! CPU ALU Source Input
  signal cpu_alu_mem_out      : std_logic_vector(31 downto 0); --! CPU ALU RAM Output
  signal cpu_branch_immediate : std_logic_vector(63 downto 0); --! CPU Branch Immediate

begin

  program_counter : entity work.pc
    port map (
      clk     => clk,
      rst     => rst,
      ld      => pc_ld,
      en      => pc_en,
      data_in => pc_in,
      cnt     => pc_out
    );

  read_only_memory : entity work.rom
    generic map (
      size => 256
    )
    port map (
      clk  => clk,
      addr => pc_out(9 downto 2),
      dout => rom_instr
    );

  registers : entity work.reg
    port map (
      clk      => clk,
      rst      => rst,
      r_addr1  => rom_instr(19 downto 15),
      r_addr2  => rom_instr(24 downto 20),
      r_data1  => reg_r_data1,
      r_data2  => reg_r_data2,
      w_addr   => rom_instr(11 downto 7),
      w_data   => cpu_alu_mem_out,
      w_enable => ctrl_reg_write
    );

  control : entity work.ctrl
    port map (
      opcode     => rom_instr(6 downto 0),
      branch     => ctrl_branch,
      imm_in     => ctrl_imm_in,
      jump       => ctrl_jump,
      mem_read   => ctrl_mem_read,
      mem_to_reg => ctrl_mem_to_reg,
      alu_op     => ctrl_alu_op,
      mem_write  => ctrl_mem_write,
      alu_src    => ctrl_alu_src,
      reg_write  => ctrl_reg_write,
      pc_imm     => ctrl_pc_imm
    );

  alu_control : entity work.alu_ctrl
    port map (
      alu_op    => ctrl_alu_op,
      instr_in  => rom_instr,
      alu_instr => alu_ctrl_alu_instr
    );

  arithmetic_logic_unit : entity work.alu
    port map (
      instr  => alu_ctrl_alu_instr,
      a_in   => reg_r_data1,
      b_in   => cpu_alu_src_data,
      c_out  => alu_out,
      z_flag => alu_z_flag
    );

  random_access_memory : entity work.ram
    generic map (
      size => 256
    )
    port map (
      clk    => clk,
      addr   => alu_out(7 downto 0),
      r_en   => ctrl_mem_read,
      w_en   => ctrl_mem_write,
      funct3 => rom_instr(14 downto 12),
      din    => reg_r_data2,
      dout   => ram_out
    );

  immedaite_generate : entity work.imm_gen
    port map (
      instr_in      => imm_gen_input,
      regs1_in      => reg_r_data1,
      immediate_out => imm_gen_output
    );

  branch_compare : entity work.branch_cmp
    port map (
      alu_op   => ctrl_alu_op,
      instr_in => rom_instr(31 downto 0),
      rs1_data => reg_r_data1,
      rs2_data => reg_r_data2,
      branch   => branch_cmp_branch
    );

  cpu_branch_immediate <= std_logic_vector(shift_left(unsigned(imm_gen_output), 1));
  pc_in                <= std_logic_vector(signed(pc_out) + signed(cpu_branch_immediate(31 downto 0)));

  --! Asynchronous Test Instruction Control
  --! @vhdlflow
  test_cpu : process (test, test_instr, rom_instr) is
  begin

    if (test = '1') then
      cpu_instr <= test_instr;
    else
      cpu_instr <= rom_instr;
    end if;

  end process test_cpu;

  --! Asynchronous ALU source.
  --! @vhdlflow
  alu_src : process (ctrl_alu_src, reg_r_data2, imm_gen_output) is
  begin

    if (ctrl_alu_src = '0') then
      cpu_alu_src_data <= reg_r_data2;
    else
      cpu_alu_src_data <= imm_gen_output(31 downto 0);
    end if;

  end process alu_src;

  --! Asynchronous Register Write Source.
  --! @vhdlflow
  reg_write_src : process (ctrl_jump, pc_out, ctrl_imm_in, imm_gen_output, ctrl_mem_to_reg, ram_out, alu_out) is
  begin

    if (ctrl_jump = '1') then
      cpu_alu_mem_out <= std_logic_vector(unsigned(pc_out) + 4);
    elsif (ctrl_imm_in = '1') then
      cpu_alu_mem_out <= imm_gen_output(31 downto 0);
    else
      if (ctrl_mem_to_reg = '1') then
        cpu_alu_mem_out <= ram_out;
      else
        cpu_alu_mem_out <= alu_out;
      end if;
    end if;

  end process reg_write_src;

  --! Asynchronous Program Counter Source.
  --! @vhdlflow
  pc_src : process (ctrl_branch, branch_cmp_branch, ctrl_jump) is
  begin

    if ((ctrl_branch = '1' and branch_cmp_branch = '1') or ctrl_jump = '1') then
      pc_en <= '0';
      pc_ld <= '1';
    else
      pc_en <= '1';
      pc_ld <= '0';
    end if;

  end process pc_src;

  --! Asynchronous Immediate Generator Source.
  --! @vhdlflow
  imm_gen_src : process (ctrl_pc_imm, pc_out, rom_instr) is
  begin

    if (ctrl_pc_imm = '1') then
      imm_gen_input <= pc_out;
    else
      imm_gen_input <= rom_instr;
    end if;

  end process imm_gen_src;

end architecture behaviour;
