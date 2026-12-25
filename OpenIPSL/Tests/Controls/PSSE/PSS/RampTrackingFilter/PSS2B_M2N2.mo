within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2B_M2N2 "PSS2B with M = 2, N = 2: order 4 in both forms (control)"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B(pSS2B(M=2, N=2, T_8=0.5, T_9=0.1));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>As in <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter.PSS2A_M2N2\"><code>PSS2A_M2N2</code></a>, both forms have order 4 and give the same result. Against PSS/E 36.2.1 (case <code>ut_pss2b_m2n2</code>) the rms error of VOTHSG is 2.15e-4 pu with either.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2B_M2N2;
