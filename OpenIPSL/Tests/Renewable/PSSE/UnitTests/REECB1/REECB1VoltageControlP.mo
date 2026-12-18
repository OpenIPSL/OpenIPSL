within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1;
model REECB1VoltageControlP
  "REECB1 with local voltage control and P priority: the limit of the voltage PI moves with the active current"
  extends BaseClasses.SMIBREECB1(
    pqflag=true,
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
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1.REECB1VoltageControl\">REECB1VoltageControl</a> with
P priority (<code>pqflag = true</code>): the limit of the voltage PI
(<a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.BaseClasses.PIwithVariableLimiter\">PIwithVariableLimiter</a>)
is <code>Iqmax = sqrt(Imax^2 - Ipcmd^2)</code>, which moves with the active current command, a variable limit. The PI's
output reaches the limit 21 ms after the fault and follows it while it falls to 0.70 pu, then rises with it after the
clearing until 2.162 s. Before the fix of OpenIPSL issue #482 the integral state wound up to 9.0 pu and held the output at
the limit until 2.32 s (the reactive power 1.49 pu at 2.2 s instead of 0.74 pu).
</p>
<p>
The network, the data and the fault are those of
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECA1.REECA1VoltageControlP\">REECA1VoltageControlP</a>,
and so is the response.
</p>
<p>
Simulate for 6 s and plot <code>pv.RenewableController.pI_No_Windup.integral.y</code>,
<code>pv.RenewableController.pI_No_Windup.y</code>, <code>pv.RenewableController.ccl.Iqmax</code>,
<code>pv.RenewableGenerator.Qgen</code> and <code>GEN1.v</code>.
</p>
</html>"));
end REECB1VoltageControlP;
