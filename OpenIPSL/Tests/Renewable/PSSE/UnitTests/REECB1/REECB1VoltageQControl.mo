within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1;
model REECB1VoltageQControl
  "REECB1 with local coordinated V/Q control: both PIs in the path, the reactive power PI on its limit during the fault"
  extends BaseClasses.SMIBREECB1(
    pqflag=false,
    Kqv=0,
    Vdip=-99,
    Vup=99,
    Xf=0.1,
    pv(QFunctionality=3, RenewableController(Kqp=0.5, Kqi=20, Kvp=0.5, Kvi=120)));
  annotation (experiment(
      StopTime=6,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1.REECB1VoltageControl\">REECB1VoltageControl</a> with
local coordinated V/Q control (<code>QFunctionality = 3</code>): the reactive power PI of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1\">REECB1</a>
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithNoVariableLimiter\">PIwithNoVariableLimiter</a>,
<code>Kqp = 0.5</code>, <code>Kqi = 20</code>, limits <code>Vmin = 0.9</code> and <code>Vmax = 1.1</code>) makes the
voltage reference of the voltage PI
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithVariableLimiter\">PIwithVariableLimiter</a>).
During the fault the reactive power rises above its reference, the output of the reactive power PI falls to
<code>Vmin</code> and its integral state is held near 0.986 pu, while the voltage PI is at <code>Iqmax</code> as in
REECB1VoltageControl. Before the fix of OpenIPSL issue #482 the state of the reactive power PI ran to -3.5 pu and that of the
voltage PI to 4.9 pu.
</p>
<p>
The network, the data and the fault are those of
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1VoltageQControl\">REECA1VoltageQControl</a>,
and so is the response.
</p>
<p>
Simulate for 6 s and plot <code>pv.RenewableController.pI_No_Windup_notVariable.integral.y</code>,
<code>pv.RenewableController.pI_No_Windup.integral.y</code>, <code>pv.RenewableGenerator.Qgen</code> and
<code>GEN1.v</code>.
</p>
</html>"));
end REECB1VoltageQControl;
