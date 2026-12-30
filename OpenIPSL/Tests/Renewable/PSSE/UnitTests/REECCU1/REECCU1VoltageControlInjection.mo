within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECCU1;
model REECCU1VoltageControlInjection
  "REECCU1 with local voltage control: the reactive current injection is on from the start"
  extends BaseClasses.SMIBREECCU1(Kqv=0.5, dQext=0);
  annotation (experiment(
      StopTime=3,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The start of the voltage PI of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECCU1\">REECCU1</a>
with local voltage control (<code>pfflag = false</code>, <code>vflag = false</code>, <code>qflag = true</code>) and the
reactive current injection on: with <code>vref0 = 1.05</code>, 0.05 pu above the initial voltage, and <code>Kqv = 0.5</code>
the injection is 0.025 pu at the start. The reference of the voltage PI is the initial terminal voltage, 1.00 pu, and is
not changed.
</p>
<p>
The PI starts at the reactive current of the power flow, 0.0542 pu, and the injection comes on top, so that the test does
not start in steady state: the terminal voltage rises to 1.007 pu in the first 0.03 s and the PI takes it back to 1.00 pu
within 0.5 s, as in PSS/E 36.2. Before the fix of OpenIPSL issue #482 the PI started lower by the injection, at 0.0292 pu,
and its reference was <code>vref0</code>: the terminal voltage went to 1.05 pu.
</p>
<p>
Simulate for 3 s and plot <code>GEN1.v</code>, <code>controller.integrator2.y</code>, <code>controller.Iqcmd</code> and
<code>converter.Qgen</code>.
</p>
</html>"));
end REECCU1VoltageControlInjection;
