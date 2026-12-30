within OpenIPSL.Tests.Controls.PSSE.ES;
model ESST4BLimits "ESST4B with the integrators of both PI regulators at their limits"
  extends ESST4B(
    eSST4B(
      T_R=0.01,
      K_IR=20,
      V_RMIN=-0.3,
      K_PM=2,
      K_IM=20,
      V_MMIN=-0.3));
  Boolean regulatorAtMax(start=false, fixed=true) "The integral part of the voltage regulator has reached V_RMAX";
  Boolean regulatorAtMin(start=false, fixed=true) "The integral part of the voltage regulator has reached V_RMIN";
  Boolean innerAtMax(start=false, fixed=true) "The integral part of the inner loop has reached V_MMAX";
  Boolean innerAtMin(start=false, fixed=true) "The integral part of the inner loop has reached V_MMIN";
equation
  when eSST4B.VR1.y > eSST4B.V_RMAX - 1e-3 then
    regulatorAtMax = true;
  end when;
  when eSST4B.VR1.y < eSST4B.V_RMIN + 1e-3 then
    regulatorAtMin = true;
  end when;
  when eSST4B.VM1.y > eSST4B.V_MMAX - 1e-3 then
    innerAtMax = true;
  end when;
  when eSST4B.VM1.y < eSST4B.V_MMIN + 1e-3 then
    innerAtMin = true;
  end when;
  when terminal() then
    assert(regulatorAtMax and regulatorAtMin, "ESST4BLimits: the integral part of the voltage regulator must reach V_RMAX and V_RMIN");
    assert(innerAtMax and innerAtMin, "ESST4BLimits: the integral part of the inner loop must reach V_MMAX and V_MMIN");
  end when;
  annotation (
experiment(StopTime=10),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.ESST4B\">Tests.Controls.PSSE.ES.ESST4B</a> with exciter data that
bring the integrators of both PI regulators to their upper and lower limits: a faster measurement (<code>T_R = 0.01</code>),
larger integral gains (<code>K_IR = 20</code>, <code>K_IM = 20</code>), an inner proportional gain different from one
(<code>K_PM = 2</code>) and lower limits closer to zero (<code>V_RMIN = -0.3</code>, <code>V_MMIN = -0.3</code>). The network, the
machine and the fault are the same.</p>
<h4>Why this test exists</h4>
<p>PSS/E limits the integral part of each regulator at the limits of the regulator output: <code>V_RMAX</code> and
<code>V_RMIN</code>, <code>V_MMAX</code> and <code>V_MMIN</code>. They are not divided by the proportional gain. With the data of
<code>ESST4B</code> and its fault of 0.15 s no integrator reaches a limit. Here both reach their upper limits during the fault, the inner loop's at
about 2.08 s and the regulator's at about 2.11 s, and their lower limits after it is cleared, at about 2.86 s and 2.87 s.
The test fails when an integrator has not reached both of its limits by the end.</p>
<p>The same case in PSS/E 36.2.1 (step 0.25 ms) holds the regulator's integral part at 1 and at -0.3, and the inner loop's at
1 and at -0.3. With the fault at PSS/E's switching instants, one step after the times of this test (applied at 2.00025 s and
cleared at 2.15025 s, <code>pwFault(t1=2.00025, t2=2.15025)</code>) and output every 0.25 ms, Dymola, OpenModelica and System Modeler differ from it by at most
2.3e-3 pu in the field voltage, which moves over about 9.4 pu, and by 4.3e-5 pu in the terminal voltage, with 3 ms around each
switching instant left out. With the fault at the times of this test, 2 s and 2.15 s, the difference in the field voltage is 5.3e-2 pu. With the limits divided
by the proportional gains the differences are 4.7 pu and 0.11 pu.</p>
<h4>What to plot</h4>
<p>The integral parts <code>eSST4B.VR1.y</code> and <code>eSST4B.VM1.y</code>, the field voltage <code>eSST4B.EFD</code> and the
terminal voltage <code>GEN1.v</code>.</p>
</html>"));
end ESST4BLimits;
