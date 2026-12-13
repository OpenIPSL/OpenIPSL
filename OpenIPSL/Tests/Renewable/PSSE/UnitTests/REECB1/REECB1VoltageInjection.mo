within OpenIPSL.Tests.Renewable.PSSE.UnitTests.REECB1;
model REECB1VoltageInjection
  "REECB1 with constant Q control: the reactive current injection is on from the start and through a fault"
  extends BaseClasses.SMIBREECB1(
    pqflag=true,
    Kqv=0.5,
    Vdip=-99,
    Vup=99,
    vref0=1.05,
    Tiq=10,
    Xf=0.25);
  annotation (experiment(
      StopTime=6,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
The reactive current injection of <a href=\"modelica://OpenIPSL.Electrical.Renewables.PSSE.ElectricalController.REECB1\">REECB1</a>,
<code>Iqinj = Kqv*(vref0 - Vt_filt)</code>, with <code>Vt_filt</code> the terminal voltage behind the lag <code>Trv</code>,
added to the command of constant Q control (<code>QFunctionality = 1</code>). It acts at all times, also without a voltage
dip (<code>Vdip = -99</code>, <code>Vup = 99</code>): with <code>vref0 = 1.05</code>, 0.05 pu above the initial voltage, and
<code>Kqv = 0.5</code> it is 0.025 pu at the start.
</p>
<p>
The lag <code>Tiq</code> starts at the reactive current of the power flow, 0.0542 pu, and the injection comes on top, so
that the test does not start in steady state: the terminal voltage rises from 1.000 to 1.010 pu within 0.2 s and stays
there until the fault, as in PSS/E 36.2. Before the fix of OpenIPSL issue #482 the lag started lower by the injection, at
0.0292 pu, and drifted towards its input with <code>Tiq = 10 s</code>: the voltage was 1.002 pu before the fault and still
rising at 6 s.
</p>
<p>
The fault (<code>Xf = 0.25</code> pu) lasts from 2 to 2.15 s. The terminal voltage falls to 0.54 pu and is 0.58 pu before the
fault is cleared.
</p>
<p>
Simulate for 6 s and plot <code>pv.RenewableController.Iqcmd</code>, <code>pv.RenewableController.integrator2.y</code>,
<code>pv.RenewableGenerator.Qgen</code> and <code>GEN1.v</code>.
</p>
</html>"));
end REECB1VoltageInjection;
