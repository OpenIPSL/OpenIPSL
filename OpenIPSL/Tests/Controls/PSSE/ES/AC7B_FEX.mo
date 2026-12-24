within OpenIPSL.Tests.Controls.PSSE.ES;
model AC7B_FEX "SMIB system with AC7B where a fault moves the rectifier past the square root of its characteristic"
  extends OpenIPSL.Tests.Controls.PSSE.ES.AC7B(aC7B(K_C=1.1, K_F1=0.2));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network, the machine and the fault (2.0 to 2.15 s) of
<a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.AC7B\">AC7B</a>, with <code>K_C = 1.1</code> and
<code>K_F1 = 0.2</code> in place of 0. It tests the guard of the square root in
<a href=\"modelica://OpenIPSL.NonElectrical.Nonlinear.FEX\">FEX</a>. The two values are chosen for this purpose, they are
not the data of an exciter.</p>
<p><code>K_C</code> loads the rectifier so much that the input <code>u</code> of <code>FEX</code> is 0.64 before the
fault, in the branch with <code>sqrt(0.75 - u^2)</code>. At the fault <code>u</code> jumps to 0.89, where that square
root has no real value. Without the guard Dymola 2026x Refresh 1 stops there, at 2.0 s. With <code>K_F1 = 0</code> the jump
is the same but Dymola does not stop, so the test needs both values.</p>
<p>During the fault <code>u</code> passes 1 and the field voltage is 0 until the fault is cleared; then <code>u</code>
returns through the last two branches. PSS/E 36.2.1 with the same data and a time step of 0.125 ms gives the same field
voltage within 3.6e-3 pu over the 10 s of the run, in Dymola 2026x Refresh 1 and OpenModelica 1.27.1 (DASSL, tolerance
1e-6), with 5 ms before and after each switching of the fault left out. Two PSS/E runs with time steps of 0.25 and
0.125 ms differ by 2.1e-2 pu, just after the fault is cleared.</p>
<p>Variables of interest: <code>aC7B.EFD</code>, and <code>u</code> and <code>y</code> of
<code>aC7B.rectifierCommutationVoltageDrop.fEX</code>.</p>
</html>"));
end AC7B_FEX;
