within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model;
record Parameters "The 41 parameters of GFM-GFL-IBR-PWM-Model in ParametersInfo order, in the DLL's own units, with the DLL's defaults"
  extends Modelica.Icons.Record;
  parameter Real Vbase(min=0.001, max=1000, unit="kV")=0.65 "RMS L-L base voltage [kV]";
  parameter Real Sbase(min=0.001, max=10000, unit="MV.A")=1000 "MVA base [MVA]";
  parameter Real Vdcbase(min=0.001, max=1000, unit="kV")=1.3 "dc base voltage [kV]";
  parameter Real KpI(min=0.001, max=100, unit="1")=0.5 "Current control proportional gain [pu/pu]";
  parameter Real KiI(min=0, max=100, unit="1")=1 "Current control integral gain [pu/pu]";
  parameter Real Wtype(min=0, max=100)=0 "Frequency generation control type [N/A]";
  parameter Real KpPLL(min=1, max=500)=20 "PLL proportional gain [pu/rad/s]";
  parameter Real KiPLL(min=0.1, max=5000)=200 "PLL integral gain [pu/rad/s]";
  parameter Real del_f_limit(min=10, max=20, unit="Hz")=12 "Delta Frequency Limit [Hz]";
  parameter Real KpP(min=0.001, max=100, unit="1")=0.5 "Active power control proportional gain [pu/pu]";
  parameter Real KiP(min=0, max=100, unit="1")=10 "Active power control integral gain [pu/pu]";
  parameter Real Qflag(min=0, max=1)=1 "Q control (0-Q,1-V) [N/A]";
  parameter Real KpQ(min=0.001, max=100, unit="1")=0.5 "Reactive power control proportional gain [pu/pu]";
  parameter Real KiQ(min=0, max=100, unit="1")=20 "Reactive power control integral gain [pu/pu]";
  parameter Real KpV(min=0.001, max=100, unit="1")=0.5 "Voltage magnitude control (PLL-base) proportional gain [pu/pu]";
  parameter Real KiV(min=0, max=1000, unit="1")=150 "Voltage magnitude control (PLL-base) integral gain [pu/pu]";
  parameter Real KpVq(min=0, max=100, unit="1")=0 "q-axis voltage magnitude control (PLL-base) proportional gain [pu/pu]";
  parameter Real KiVq(min=0, max=1000, unit="1")=0 "q-axis voltage magnitude control (PLL-base) integral gain [pu/pu]";
  parameter Real Imax(min=1, max=1.7, unit="1")=1.2 "Maximum value of current magnitude [pu]";
  parameter Real Pmax(min=0, max=1, unit="1")=1 "Maximum value of active power [pu]";
  parameter Real Pmin(min=-1, max=0, unit="1")=0 "Minimum value of active power [pu]";
  parameter Real Qmax(min=0, max=1, unit="1")=1 "Maximum value of reactive power [pu]";
  parameter Real Qmin(min=-1, max=0, unit="1")=-1 "Minimum value of reactive power [pu]";
  parameter Real PQflag(min=0, max=1)=1 "PQ priority (0-P,1-Q) [N/A]";
  parameter Real KfDroop(min=0, max=500, unit="1")=30 "Frequency droop gain [pu/pu]";
  parameter Real KvDroop(min=0, max=500, unit="1")=22.22 "Voltage droop gain [pu/pu]";
  parameter Real K_POD(min=0, max=50, unit="1")=0 "Power Oscillation Damper Gain [pu/pu]";
  parameter Real T_POD(min=0.001, max=1, unit="s")=0.01 "Power Oscillation Damper Time constant [s]";
  parameter Real T1_POD(min=0.001, max=1, unit="s")=0.01 "Power Oscillation Damper Lead [s]";
  parameter Real T2_POD(min=0.001, max=1, unit="s")=0.001 "Power Oscillation Damper Lag [s]";
  parameter Real POD_min(min=-1, max=0, unit="1")=-0.5 "Power Oscillation Damper Min Limit [pu]";
  parameter Real POD_max(min=0, max=1, unit="1")=0.5 "Power Oscillation Damper Max Limit [pu]";
  parameter Real Vdip(min=0.7, max=0.9, unit="1")=0.8 "Under voltage threshold to freeze [pu]";
  parameter Real Vup(min=1.1, max=1.3, unit="1")=1.2 "Over voltage threshold to freeze [pu]";
  parameter Real KpVdq(min=0, max=100, unit="1")=3 "Vd and Vq proportional gain [pu]";
  parameter Real KiVdq(min=0, max=100, unit="1")=10 "Vd and Vq proportional gain [pu]";
  parameter Real Tr(min=0, max=0.1, unit="s")=0.001 "Power measurement transducer [s]";
  parameter Real Rchoke(min=0, max=1, unit="1")=0 "Filter resistance [pu]";
  parameter Real Lchoke(min=0.001, max=1, unit="1")=0.15 "Filter inductance [pu]";
  parameter Real Cfilt(min=0.001, max=1, unit="1")=0.01666 "Filter capacitance [pu]";
  parameter Real Rdamp(min=0.001, max=10, unit="1")=9.4868 "Filter damper resistance [pu]";
  annotation (Documentation(info="<html>
<p>
One record parameter per entry of <code>ParametersInfo</code>, with the DLL's default value, limits, unit and description, so that the record reads like the model's own parameter table. The block hands the record to the DLL as a vector in this order (an integer parameter is rounded by the adapter to the DLL's integer type; a <code>c_string_T</code> parameter keeps its DLL default). Extend this record for the parameter sets of a study.
</p>
<table cellspacing=\"0\" cellpadding=\"2\" border=\"1\">
<tr><th>Name</th><th>Description</th><th>Unit</th><th>Type</th><th>Default</th><th>Min</th><th>Max</th><th>Fixed; group</th></tr>
<tr><td>Vbase</td><td>RMS L-L base voltage</td><td>kV</td><td>real64_T</td><td>0.65</td><td>0.001</td><td>1000</td><td>0</td></tr>
<tr><td>Sbase</td><td>MVA base</td><td>MVA</td><td>real64_T</td><td>1000</td><td>0.001</td><td>10000</td><td>0</td></tr>
<tr><td>Vdcbase</td><td>dc base voltage</td><td>kV</td><td>real64_T</td><td>1.3</td><td>0.001</td><td>1000</td><td>0</td></tr>
<tr><td>KpI</td><td>Current control proportional gain</td><td>pu/pu</td><td>real64_T</td><td>0.5</td><td>0.001</td><td>100</td><td>0</td></tr>
<tr><td>KiI</td><td>Current control integral gain</td><td>pu/pu</td><td>real64_T</td><td>1</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>Wtype</td><td>Frequency generation control type</td><td>N/A</td><td>real64_T</td><td>0</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>KpPLL</td><td>PLL proportional gain</td><td>pu/rad/s</td><td>real64_T</td><td>20</td><td>1</td><td>500</td><td>0</td></tr>
<tr><td>KiPLL</td><td>PLL integral gain</td><td>pu/rad/s</td><td>real64_T</td><td>200</td><td>0.1</td><td>5000</td><td>0</td></tr>
<tr><td>del_f_limit</td><td>Delta Frequency Limit</td><td>Hz</td><td>real64_T</td><td>12</td><td>10</td><td>20</td><td>0</td></tr>
<tr><td>KpP</td><td>Active power control proportional gain</td><td>pu/pu</td><td>real64_T</td><td>0.5</td><td>0.001</td><td>100</td><td>0</td></tr>
<tr><td>KiP</td><td>Active power control integral gain</td><td>pu/pu</td><td>real64_T</td><td>10</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>Qflag</td><td>Q control (0-Q,1-V)</td><td>N/A</td><td>real64_T</td><td>1</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>KpQ</td><td>Reactive power control proportional gain</td><td>pu/pu</td><td>real64_T</td><td>0.5</td><td>0.001</td><td>100</td><td>0</td></tr>
<tr><td>KiQ</td><td>Reactive power control integral gain</td><td>pu/pu</td><td>real64_T</td><td>20</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>KpV</td><td>Voltage magnitude control (PLL-base) proportional gain</td><td>pu/pu</td><td>real64_T</td><td>0.5</td><td>0.001</td><td>100</td><td>0</td></tr>
<tr><td>KiV</td><td>Voltage magnitude control (PLL-base) integral gain</td><td>pu/pu</td><td>real64_T</td><td>150</td><td>0</td><td>1000</td><td>0</td></tr>
<tr><td>KpVq</td><td>q-axis voltage magnitude control (PLL-base) proportional gain</td><td>pu/pu</td><td>real64_T</td><td>0</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>KiVq</td><td>q-axis voltage magnitude control (PLL-base) integral gain</td><td>pu/pu</td><td>real64_T</td><td>0</td><td>0</td><td>1000</td><td>0</td></tr>
<tr><td>Imax</td><td>Maximum value of current magnitude</td><td>pu</td><td>real64_T</td><td>1.2</td><td>1</td><td>1.7</td><td>0</td></tr>
<tr><td>Pmax</td><td>Maximum value of active power</td><td>pu</td><td>real64_T</td><td>1</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>Pmin</td><td>Minimum value of active power</td><td>pu</td><td>real64_T</td><td>0</td><td>-1</td><td>0</td><td>0</td></tr>
<tr><td>Qmax</td><td>Maximum value of reactive power</td><td>pu</td><td>real64_T</td><td>1</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>Qmin</td><td>Minimum value of reactive power</td><td>pu</td><td>real64_T</td><td>-1</td><td>-1</td><td>0</td><td>0</td></tr>
<tr><td>PQflag</td><td>PQ priority (0-P,1-Q)</td><td>N/A</td><td>real64_T</td><td>1</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>KfDroop</td><td>Frequency droop gain</td><td>pu/pu</td><td>real64_T</td><td>30</td><td>0</td><td>500</td><td>0</td></tr>
<tr><td>KvDroop</td><td>Voltage droop gain</td><td>pu/pu</td><td>real64_T</td><td>22.22</td><td>0</td><td>500</td><td>0</td></tr>
<tr><td>K_POD</td><td>Power Oscillation Damper Gain</td><td>pu/pu</td><td>real64_T</td><td>0</td><td>0</td><td>50</td><td>0</td></tr>
<tr><td>T_POD</td><td>Power Oscillation Damper Time constant</td><td>s</td><td>real64_T</td><td>0.01</td><td>0.001</td><td>1</td><td>0</td></tr>
<tr><td>T1_POD</td><td>Power Oscillation Damper Lead</td><td>s</td><td>real64_T</td><td>0.01</td><td>0.001</td><td>1</td><td>0</td></tr>
<tr><td>T2_POD</td><td>Power Oscillation Damper Lag</td><td>s</td><td>real64_T</td><td>0.001</td><td>0.001</td><td>1</td><td>0</td></tr>
<tr><td>POD_min</td><td>Power Oscillation Damper Min Limit</td><td>pu</td><td>real64_T</td><td>-0.5</td><td>-1</td><td>0</td><td>0</td></tr>
<tr><td>POD_max</td><td>Power Oscillation Damper Max Limit</td><td>pu</td><td>real64_T</td><td>0.5</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>Vdip</td><td>Under voltage threshold to freeze</td><td>pu</td><td>real64_T</td><td>0.8</td><td>0.7</td><td>0.9</td><td>0</td></tr>
<tr><td>Vup</td><td>Over voltage threshold to freeze</td><td>pu</td><td>real64_T</td><td>1.2</td><td>1.1</td><td>1.3</td><td>0</td></tr>
<tr><td>KpVdq</td><td>Vd and Vq proportional gain</td><td>pu</td><td>real64_T</td><td>3</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>KiVdq</td><td>Vd and Vq proportional gain</td><td>pu</td><td>real64_T</td><td>10</td><td>0</td><td>100</td><td>0</td></tr>
<tr><td>Tr</td><td>Power measurement transducer</td><td>s</td><td>real64_T</td><td>0.001</td><td>0</td><td>0.1</td><td>0</td></tr>
<tr><td>Rchoke</td><td>Filter resistance</td><td>pu</td><td>real64_T</td><td>0</td><td>0</td><td>1</td><td>0</td></tr>
<tr><td>Lchoke</td><td>Filter inductance</td><td>pu</td><td>real64_T</td><td>0.15</td><td>0.001</td><td>1</td><td>0</td></tr>
<tr><td>Cfilt</td><td>Filter capacitance</td><td>pu</td><td>real64_T</td><td>0.01666</td><td>0.001</td><td>1</td><td>0</td></tr>
<tr><td>Rdamp</td><td>Filter damper resistance</td><td>pu</td><td>real64_T</td><td>9.4868</td><td>0.001</td><td>10</td><td>0</td></tr>
</table>
<p>
Generated by <code>tb958mo.py</code> 0.4.0 (2026-12-12) from <code>Model_GetInfo()</code> of the library <code>GFM_GFL_IBR</code> (Model_Info fingerprint <code>b2dcbf2690acc11da4b0bf3835fec0c28be5cda9dee67fcb866e96b92cef6f89</code>). Regenerate rather than edit.
</p>
</html>"));
end Parameters;
