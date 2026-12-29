within OpenIPSL.Tests.Controls.PSSE.PSS;
model STABNIMachineBase "SMIB system to test functionality of STABNI model, with a machine base other than the system base"
  extends STABNI(gENROE(M_b=50000000));
  annotation (
experiment(StopTime=10),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.STABNI\">Tests.Controls.PSSE.PSS.STABNI</a> with the
machine's base <code>M_b</code> 50 MVA, half the system base, and the same data per unit of it. The stabilizer's
input <code>PELEC</code> is on the machine base (0.8 pu before the fault, where the machine gives 40 MW), as PSS/E
36.2.1 feeds it: with the system base the stabilizer's gain would be halved, and its output would differ from PSS/E's
by 9e-3 pu rms instead of about 1e-4 pu. Simulate it for 10 s and plot the signals named in
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.STABNI\">Tests.Controls.PSSE.PSS.STABNI</a>.</p>
</html>"));
end STABNIMachineBase;
