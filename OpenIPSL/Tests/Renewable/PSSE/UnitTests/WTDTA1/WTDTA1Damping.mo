within OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1;
model WTDTA1Damping "The shaft oscillation of WTDTA1 with the machine damping factor DAMP"
  extends WTDTA1ShaftOscillation(DAMP=2);
  annotation (experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06,
      __Dymola_Algorithm="Dassl"), Documentation(info="<html>
<p>
<a href=\"modelica://OpenIPSL.Tests.Renewable.PSSE.UnitTests.WTDTA1.WTDTA1ShaftOscillation\">WTDTA1ShaftOscillation</a> with the
machine damping factor <code>DAMP = 2</code> pu, the only parameter of WTDTA1 that the other test leaves at zero. The oscillation of the
generator speed has a damping of 10.5 %, as in PSS/E 36.2.1 (a damped sinusoid with a quadratic trend, fitted from 2.6 to 5.5 s); the
largest difference from PSS/E is 2.2e-4 pu. The PSS/E twin is the unit test <code>ut_wtdta1_damp</code>.
</p>
<p>
Simulate for 10 s and plot <code>wind.DriveTrain.wg</code>, <code>wind.DriveTrain.wt</code> and
<code>wind.RenewableGenerator.Pgen</code>.
</p>
</html>"));
end WTDTA1Damping;
