within OpenIPSL.Tests.Controls.PSSE.Relays;
model TestTripAtBreakerExpiry "Unit test: a FRQTPAT or VTGTPAT stage trips when its signal leaves the band again at the instant its breaker timer expires"
  extends Modelica.Icons.Example;

  inner OpenIPSL.Electrical.SystemBase SysData(S_b=100e6, fn=60.0)
    "System base power and nominal frequency"
    annotation (Placement(transformation(extent={{-100,80},{-60,100}})));

  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufTimer(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.125}, TB={0.125})
    "Case 1: under-frequency again when the breaker timer expires, read from the relay: trip at 1.25 s"
    annotation (Placement(transformation(extent={{-20,50},{0,70}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufTime(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.125}, TB={0.125})
    "Case 2: under-frequency again at 1.25 s, the breaker expiry: trip at 1.25 s"
    annotation (Placement(transformation(extent={{-20,10},{0,30}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT ufLater(
    useFrequencyInput=true, FL={57.0}, FU={62.0}, TP={0.125}, TB={0.125})
    "Case 3: under-frequency again at 1.3125 s, after the breaker expiry: trip at 1.25 s"
    annotation (Placement(transformation(extent={{-20,-30},{0,-10}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT uvTimer(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.125}, TB={0.125})
    "Case 4: as Case 1, under-voltage: trip at 1.25 s"
    annotation (Placement(transformation(extent={{70,50},{90,70}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT uvTime(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.125}, TB={0.125})
    "Case 5: as Case 2, under-voltage: trip at 1.25 s"
    annotation (Placement(transformation(extent={{70,10},{90,30}})));
  OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT uvLater(
    useVoltageInput=true, VL={0.70}, VU={1.20}, TP={0.125}, TB={0.125})
    "Case 6: as Case 3, under-voltage: trip at 1.25 s"
    annotation (Placement(transformation(extent={{70,-30},{90,-10}})));

  Modelica.Blocks.Sources.RealExpression fTimer(y=if (time >= 1.0 and time < 1.1875) or time >= pre(tExpF) then 56.5 else 60.0)
    "Dip from 1.0 s to 1.1875 s, dip again from the expiry of the relay's breaker timer"
    annotation (Placement(transformation(extent={{-70,50},{-40,70}})));
  Modelica.Blocks.Sources.RealExpression fTime(y=if (time >= 1.0 and time < 1.1875) or time >= 1.25 then 56.5 else 60.0)
    "Dip from 1.0 s to 1.1875 s, dip again from 1.25 s"
    annotation (Placement(transformation(extent={{-70,10},{-40,30}})));
  Modelica.Blocks.Sources.RealExpression fLater(y=if (time >= 1.0 and time < 1.1875) or time >= 1.3125 then 56.5 else 60.0)
    "Dip from 1.0 s to 1.1875 s, dip again from 1.3125 s"
    annotation (Placement(transformation(extent={{-70,-30},{-40,-10}})));
  Modelica.Blocks.Sources.RealExpression vTimer(y=if (time >= 1.0 and time < 1.1875) or time >= pre(tExpV) then 0.5 else 1.0)
    "Dip from 1.0 s to 1.1875 s, dip again from the expiry of the relay's breaker timer"
    annotation (Placement(transformation(extent={{20,50},{50,70}})));
  Modelica.Blocks.Sources.RealExpression vTime(y=if (time >= 1.0 and time < 1.1875) or time >= 1.25 then 0.5 else 1.0)
    "Dip from 1.0 s to 1.1875 s, dip again from 1.25 s"
    annotation (Placement(transformation(extent={{20,10},{50,30}})));
  Modelica.Blocks.Sources.RealExpression vLater(y=if (time >= 1.0 and time < 1.1875) or time >= 1.3125 then 0.5 else 1.0)
    "Dip from 1.0 s to 1.1875 s, dip again from 1.3125 s"
    annotation (Placement(transformation(extent={{20,-30},{50,-10}})));

  discrete Modelica.Units.SI.Time tExpF(start=9999.0, fixed=true)
    "Breaker expiry of ufTimer, read from its timerMemory when it latches";
  discrete Modelica.Units.SI.Time tExpV(start=9999.0, fixed=true)
    "Breaker expiry of uvTimer, read from its timerMemory when it latches";

equation
  when ufTimer.timerStatus[1] == 2 then
    tExpF = ufTimer.timerMemory[1] "The breaker timer runs from the latch until timerMemory";
  end when;
  when uvTimer.timerStatus[1] == 2 then
    tExpV = uvTimer.timerMemory[1] "The breaker timer runs from the latch until timerMemory";
  end when;
  connect(fTimer.y, ufTimer.f_in) annotation (Line(points={{-38.5,60},{-22,60}}, color={0,0,127}));
  connect(fTime.y, ufTime.f_in) annotation (Line(points={{-38.5,20},{-22,20}}, color={0,0,127}));
  connect(fLater.y, ufLater.f_in) annotation (Line(points={{-38.5,-20},{-22,-20}}, color={0,0,127}));
  connect(vTimer.y, uvTimer.V_in) annotation (Line(points={{51.5,60},{68,60}}, color={0,0,127}));
  connect(vTime.y, uvTime.V_in) annotation (Line(points={{51.5,20},{68,20}}, color={0,0,127}));
  connect(vLater.y, uvLater.V_in) annotation (Line(points={{51.5,-20},{68,-20}}, color={0,0,127}));

  annotation (
    experiment(StopTime=2.0, Tolerance=1e-6),
    Documentation(info="<html>
<p>Unit test of the breaker timer of <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.FRQTPAT\">FRQTPAT</a> (Cases 1 to 3) and <a href=\"modelica://OpenIPSL.Electrical.Controls.PSSE.Relays.VTGTPAT\">VTGTPAT</a> (Cases 4 to 6). Each relay has one stage with <code>TP = TB = 0.125</code> s. The signal leaves the band at 1.0 s, so the stage picks up; it is still outside at 1.125 s, so the stage latches and its breaker timer runs until 1.25 s; the signal returns inside the band at 1.1875 s, which does not stop the breaker timer. The signal then leaves the band again:</p>
<ul>
<li>Cases 1 and 4: at the instant the breaker timer expires, read from the relay's <code>timerMemory</code> when the stage latches (<code>tExpF</code>, <code>tExpV</code>), so that the two coincide in every tool.</li>
<li>Cases 2 and 5: at 1.25 s. The times are multiples of 1/16 s, exact in floating point, so this falls on the breaker expiry where a tool places the timer's events at their exact times; a tool that locates them by a zero-crossing search places the expiry a little later, and the two do not coincide. A signal held over a sample period, with a pickup time that is a multiple of that period, gives the same coincidence in a simulation.</li>
<li>Cases 3 and 6: at 1.3125 s, after the breaker timer has expired.</li>
</ul>
<p>All six stages must trip at the breaker expiry, 1.25 s: <code>trip = true</code>, <code>timerStatus = 3</code> and <code>timerMemory = 1.25</code> from then on. Before the correction of the stage logic made with this test, a stage did not trip at all when the signal left the band at the very instant its breaker timer expired: the band crossing was handled in place of the expiry, and the stage stayed at <code>timerStatus = 2</code> for the rest of the simulation.</p>
</html>"));
end TestTripAtBreakerExpiry;
