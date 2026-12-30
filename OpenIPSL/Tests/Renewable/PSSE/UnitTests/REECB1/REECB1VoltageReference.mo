within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1;
model REECB1VoltageReference
  "REECB1 with local voltage control: the voltage follows a step of the reference"
  extends BaseClasses.SMIBREECB1Reference;
  annotation (experiment(
      StopTime=3,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The reference of the voltage PI of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1\">REECB1</a>
with local voltage control (<code>pfflag = false</code>, <code>vflag = false</code>, <code>qflag = true</code>). It starts
at the initial terminal voltage and follows the changes of <code>Qext</code>: a step of 0.02 at 1 s takes the terminal
voltage from 1.00 to 1.02 pu, as in PSS/E 36.2. Before the fix of OpenIPSL issue #482 the step changed nothing.
</p>
<p>
<code>vref0 = 1.05</code> has no effect here: it is the reference of the reactive current injection, which is off
(<code>Kqv = 0</code>). Before the fix it was the
reference of the voltage PI too, and took the terminal voltage to 1.05 pu within the first second.
</p>
<p>
Simulate for 3 s and plot <code>GEN1.v</code>, <code>controller.Qext</code>, <code>controller.VFlag.y</code> and
<code>converter.Qgen</code>.
</p>
</html>"));
end REECB1VoltageReference;
