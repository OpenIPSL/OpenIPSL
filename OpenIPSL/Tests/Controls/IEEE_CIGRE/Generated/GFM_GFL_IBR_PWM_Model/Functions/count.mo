within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.GFM_GFL_IBR_PWM_Model.Functions;
function count "Scalar counts of the DLL model: 0 inputs, 1 outputs, 2 parameters, 3 double states"
  input Integer what "0 scalar inputs, 1 scalar outputs, 2 scalar parameters, 3 double states (the adapter header lists the other requests)";
  output Integer n "Count, or -1 for an unknown selector";
  external "C" n = GFM_GFL_IBR_oipsl_count(what)
    annotation (Library="GFM_GFL_IBR", LibraryDirectory="modelica://OpenIPSL/Resources/Library");
  annotation (Documentation(info="<html>
<p>
Reads the counts from <code>Model_GetInfo()</code>: 12 scalar inputs, 12 scalar outputs, 41 parameters and 36 double states for the library this package was generated from. The block asserts on these four counts in an <code>initial algorithm</code>, so that a library built from another model, or from another version of this one, is caught before the first step.
</p>
</html>"));
end count;
