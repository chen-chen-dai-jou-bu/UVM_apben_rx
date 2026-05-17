# ==============================
# HW2 ??filelist_apbrx.f
# TB + RTL compile order
# ==============================

# ---- Include dirs (TB) ----
+incdir+testbench
+incdir+testbench/interfaces
+incdir+testbench/packages
+incdir+testbench/packages
+incdir+testbench/agent_rx
+incdir+testbench/agent_rx/transactions
+incdir+testbench/agent_rx/sequences
+incdir+testbench/agent_apb
+incdir+testbench/agent_apb/transactions
+incdir+testbench/agent_apb/sequences
+incdir+testbench/tb_env
+incdir+testbench/tests

# ---- Include dirs (RTL) ----
+incdir+rtl

# ------------------------------------------------------------
# TB interfaces (compile before package)
# ------------------------------------------------------------
testbench/interfaces/rx_intf.sv
testbench/interfaces/apb_intf.sv

# ------------------------------------------------------------
# Central TB package (includes ALL TB classes)
# Compile this first among TB classes
# ------------------------------------------------------------
testbench/packages/rxeng_vip_pkg.sv

# ------------------------------------------------------------
# Test classes (standalone; will import package)
# ------------------------------------------------------------
testbench/tests/rxseq_launcher.sv
testbench/tests/apbrx_test.sv

# ------------------------------------------------------------
# TB top (module): clocks/resets, VIF publish, DUT instance
# Top module is specified in Makefile
# ------------------------------------------------------------
testbench/tb_env/uvmtb_apbrx.sv

# ------------------------------------------------------------
# RTL (submodules first, top last)
# ------------------------------------------------------------
rtl/rx_eng.vp
rtl/reg_apb.vp
rtl/apben_rx.v