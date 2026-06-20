#!/bin/bash

# 
# Vivado(TM)
# runme.sh: a Vivado-generated Runs Script for UNIX
# Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
# Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
# 

echo "This script was generated under a different operating system."
echo "Please update the PATH and LD_LIBRARY_PATH variables below, before executing this script"
exit

if [ -z "$PATH" ]; then
  PATH=D:/00_TOOLS/AMDDesignT/2025.2/Vitis/bin;D:/00_TOOLS/AMDDesignT/2025.2/Vivado/ids_lite/ISE/bin/nt64;D:/00_TOOLS/AMDDesignT/2025.2/Vivado/ids_lite/ISE/lib/nt64:D:/00_TOOLS/AMDDesignT/2025.2/Vivado/bin
else
  PATH=D:/00_TOOLS/AMDDesignT/2025.2/Vitis/bin;D:/00_TOOLS/AMDDesignT/2025.2/Vivado/ids_lite/ISE/bin/nt64;D:/00_TOOLS/AMDDesignT/2025.2/Vivado/ids_lite/ISE/lib/nt64:D:/00_TOOLS/AMDDesignT/2025.2/Vivado/bin:$PATH
fi
export PATH

if [ -z "$LD_LIBRARY_PATH" ]; then
  LD_LIBRARY_PATH=
else
  LD_LIBRARY_PATH=:$LD_LIBRARY_PATH
fi
export LD_LIBRARY_PATH

HD_PWD='D:/2026_work/26_AI/00_260620/proj_basys3/project_verilog95_25Mhz/project_basys3_25M/project_basys3_25M.runs/impl_1'
cd "$HD_PWD"

HD_LOG=runme.log
/bin/touch $HD_LOG

ISEStep="./ISEWrap.sh"
EAStep()
{
     $ISEStep $HD_LOG "$@" >> $HD_LOG 2>&1
     if [ $? -ne 0 ]
     then
         exit
     fi
}

# pre-commands:
/bin/touch .write_bitstream.begin.rst
EAStep vivado -log top_3ips_comb.vdi -applog -m64 -product Vivado -messageDb vivado.pb -mode batch -source top_3ips_comb.tcl -notrace


