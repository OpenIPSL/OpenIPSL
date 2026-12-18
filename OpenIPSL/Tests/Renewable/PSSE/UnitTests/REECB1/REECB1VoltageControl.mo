within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1;
model REECB1VoltageControl
  "REECB1 with local voltage control: the voltage PI reaches its limit during the fault and slides along it"
  extends BaseClasses.SMIBREECB1(
    pqflag=false,
    Kqv=0,
    Vdip=-99,
    Vup=99,
    Xf=0.1,
    pv(QFunctionality=2, RenewableController(Kvp=0.5, Kvi=120)));
  annotation (experiment(
      StopTime=6,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The non-windup limit of the voltage PI of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1\">REECB1</a>
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithVariableLimiter\">PIwithVariableLimiter</a>,
gains <code>Kvp = 0.5</code>, <code>Kvi = 120</code>, limits <code>Iqmin</code> and <code>Iqmax</code>), with the PI in the
signal path: local voltage control (<code>QFunctionality = 2</code>), so that the PI makes the reactive current command.
The voltage dip logic is off (<code>Vdip = -99</code>, <code>Vup = 99</code>), so that the dip does not hold the PI's
state, and so is the injection (<code>Kqv = 0</code>). With Q priority (<code>pqflag = false</code>) the limit is
<code>Iqmax = Imax = 1.1</code>.
</p>
<p>
The fault (<code>Xf = 0.1</code> pu) takes the terminal voltage to 0.33 pu, and the PI's output reaches the limit 25 ms
later. During the rest of the fault the output stays there and the integral state only rises from 0.88 to 0.95 pu, as the
voltage error shrinks; it leaves the limit about 5 ms after the clearing. Before the fix of OpenIPSL issue #482 the state
wound up to 6.5 pu and held the output at the limit for 0.11 s after the clearing (the reactive power 1.67 pu at 2.2 s
instead of 0.38 pu). The active current limit <code>sqrt(Imax^2 - Iqcmd^2)</code> is zero while the reactive current
command is at <code>Imax</code>.
</p>
<p>
The network, the data and the fault are those of
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1VoltageControl\">REECA1VoltageControl</a>,
and so is the response.
</p>
<p>
Simulate for 6 s and plot <code>pv.RenewableController.pI_No_Windup.integral.y</code>,
<code>pv.RenewableController.pI_No_Windup.y</code>, <code>pv.RenewableController.ccl.Iqmax</code>,
<code>pv.RenewableGenerator.Qgen</code> and <code>GEN1.v</code>.
</p>
</html>"));
end REECB1VoltageControl;
