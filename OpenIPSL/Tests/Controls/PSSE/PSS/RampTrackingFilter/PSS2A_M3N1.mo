within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2A_M3N1 "PSS2A with M = 3, N = 1: order 3, 4 in OpenIPSL 3.1.0"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A(pSS2A(T_w1=5, M=3, N=1));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>With N = 1 the form of OpenIPSL 3.1.0 always had one lag too many. The filter has order 3; in OpenIPSL 3.1.0 it had order 4. Against PSS/E 36.2.1 (case <code>ut_pss2a_m3n1</code>) the rms error of VOTHSG is 9.84e-5 pu with order 3 and 2.33e-3 pu with order 4.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2A_M3N1;
