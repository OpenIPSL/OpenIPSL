within OpenIPSL.Tests.Controls.PSSE.ES;
model URST5TMovingLimit "SMIB system with URST5T on a regulator limit that follows the terminal voltage through a fault"
  extends OpenIPSL.Tests.Controls.PSSE.ES.URST5T(
    uRST5T(
      T_C1=0.8,
      T_B1=6,
      T_C2=0.08,
      T_B2=0.01,
      KR=200,
      V_RMAX=5,
      V_RMIN=-4,
      T_1=0.2));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p>The network and the machine of <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.ES.URST5T\">URST5T</a>, with the
gain, the lead-lag data and the limits of the ST5B test, and <code>T_1 = 0.2</code> s as the time constant of the last
lag. The fault is that of the test it extends, from 2.0 to 2.15 s.</p>
<p>The regulator reaches its limit <code>V_RMAX*V_T</code> at 2.07 s, during the fault. The limit follows the terminal
voltage down and, when the fault is cleared, up again. The output of the lag must stay on the limit during the fault
and move on from there with the time constant <code>T_1</code>. If its state runs past the limit instead, the output
jumps up with the limit when the fault is cleared.</p>
<p>PSS/E 36.2.1 with the same data gives a field voltage of 2.233 pu 20 ms after the fault is cleared, and 3.275 pu is
what a lag that runs past its limit gives. Over the 10 s of the run, 5 ms before and after each switching of the fault
left out, the field voltage agrees with PSS/E within 2.9e-3 pu in Dymola 2026x Refresh 1 and OpenModelica 1.27.1
(DASSL, tolerance 1e-6); two PSS/E runs with time steps of 0.25 and 0.125 ms differ by 2.7e-3 pu.
PSS/E's times are read from its own time column.</p>
<p>Variables of interest: <code>uRST5T.EFD</code>, and <code>y</code>, <code>state</code> and <code>outMax</code> of
<code>uRST5T.simpleLagLimVar</code>.</p>
</html>"));
end URST5TMovingLimit;
