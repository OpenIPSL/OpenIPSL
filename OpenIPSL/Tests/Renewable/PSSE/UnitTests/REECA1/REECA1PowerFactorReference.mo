within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1;
model REECA1PowerFactorReference
  "REECA1 with the power factor reference and the voltage PI alone: it stays on its power flow"
  extends BaseClasses.SMIBREECA1Reference(pfflag=true);
  annotation (experiment(
      StopTime=3,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The reference of the voltage PI of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECA1\">REECA1</a>
with the power factor reference (<code>pfflag = true</code>, <code>vflag = false</code>, <code>qflag = true</code>). It is the
reactive power of the power factor control plus a constant that makes it start at the initial terminal voltage, so that the
unit stays on its power flow, at 1.00 pu, as in PSS/E 36.2. Before the fix of OpenIPSL issue #482 the constant was missing
and the terminal voltage went to <code>Vmin</code>, 0.9 pu.
</p>
<p>
The step of <code>Qext</code> at 1 s changes nothing, because <code>Qext</code> is not used with <code>pfflag = true</code>.
</p>
<p>
Simulate for 3 s and plot <code>GEN1.v</code>, <code>controller.VFlag.y</code> and <code>converter.Qgen</code>.
</p>
</html>"));
end REECA1PowerFactorReference;
