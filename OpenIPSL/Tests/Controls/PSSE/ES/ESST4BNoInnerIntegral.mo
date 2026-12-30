within OpenIPSL.Tests.Controls.PSSE.ES;
model ESST4BNoInnerIntegral "ESST4B without an integral part in the inner loop, K_IM = 0"
  extends ESST4B(
    eSST4B(
      T_R=0,
      K_PR=10.75,
      K_IR=10.75,
      T_A=0.02,
      K_IM=0,
      V_MMAX=99,
      V_MMIN=-99,
      K_G=0,
      K_P=9.3,
      K_I=0,
      V_BMAX=11.63,
      K_C=0.113,
      X_L=0.124));
  parameter Real VR1_0(fixed=false) "Start value of the integral part of the voltage regulator";
  parameter Real VM1_0(fixed=false) "Start value of the integral part of the inner loop";
initial equation
  VR1_0 = eSST4B.VR1.y;
  VM1_0 = eSST4B.VM1.y;
equation
  assert(abs(VM1_0) < 1e-9, "ESST4BNoInnerIntegral: the integral part of the inner loop must start at 0, as in PSS/E");
  assert(abs(VR1_0 - 0.142935) < 1e-5, "ESST4BNoInnerIntegral: the integral part of the voltage regulator must start at 0.142935 pu, as in PSS/E");
  annotation (
experiment(StopTime=10),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ESST4B\">Tests.Controls.PSSE.ES.ESST4B</a> with the first sample data
set of IEEE Std 421.5 for the Type ST4B, the record
<a href=\"modelica://OpenIPSL.Data.PowerPlant.IEEE421.ESData.ST.ESST4B1\">Data.PowerPlant.IEEE421.ESData.ST.ESST4B1</a>. Its inner
loop has no integral part, <code>K_IM = 0</code>. The network, the machine and the fault are the same.</p>
<h4>Why this test exists</h4>
<p>With <code>K_IM = 0</code> the integral part of the inner loop stays at its start value. PSS/E starts it at zero, and the voltage
regulator then supplies the whole input of the inner loop. A constant offset in the inner loop gives the same steady state,
but the regulator starts further from its limit <code>V_RMAX</code>, and the fault reaches that limit at another field
voltage.</p>
<p>The same case in PSS/E 36.2.1 (step 0.25 ms) starts with a regulator integral part of 0.142935 pu and an inner one of 0.
With the fault at PSS/E's switching instants, one step after the times of this test (applied at 2.00025 s and cleared at
2.15025 s, <code>pwFault(t1=2.00025, t2=2.15025)</code>) and output every 0.25 ms, Dymola, OpenModelica and System Modeler differ from it by at most 1.0e-3 pu
in the field voltage, which moves over about 10.8 pu, and by 1.0e-5 pu in the terminal voltage, with 3 ms around each switching instant
left out. With the fault at the times of this test, 2 s and 2.15 s, the difference in the field voltage is 6.9e-2 pu. With an offset in the
inner loop the differences are 1.8 pu and 0.018 pu. The test fails when the two integral parts do not start at these values.</p>
<h4>What to plot</h4>
<p>The integral parts <code>eSST4B.VR1.y</code> and <code>eSST4B.VM1.y</code>, the field voltage <code>eSST4B.EFD</code> and the
terminal voltage <code>GEN1.v</code>.</p>
</html>"));
end ESST4BNoInnerIntegral;
