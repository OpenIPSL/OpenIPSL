/*
File: states_model.c (OpenIPSL, Resources/C-Sources/IEEE_CIGRE/test)

A small model written to the IEEE/CIGRE DLL Modeling Standard (API V2), for the C tests only (it is built into
the test library StatesTest and never installed). SCRX9 and GFM_GFL_IBR have double states only; this model
has states of all three types, so that the adapter's state snapshots (getStates, setStates, createWithStates)
are tested for the float and int arrays and for their order (double, float, int):
  - DoubleStates[0]  sum of gain * u over the calls
  - DoubleStates[1]  u of the previous call
  - FloatStates[0]   sum of u over the calls, in single precision
  - IntStates[0]     number of calls
  - IntStates[1]     sign of u at the previous call (-1, 0 or 1)
Output y = DoubleStates[0] + DoubleStates[1] + FloatStates[0] + IntStates[0] + IntStates[1], formed after
DoubleStates[0], FloatStates[0] and IntStates[0] are updated and before DoubleStates[1] and IntStates[1] take
the u of this call: the updated sums and count, and the u and sign of the previous call.
Model_Initialize sets IntStates[0] to the initial output rounded, the other states to 0.

Copyright (c) 2016-2026 Luigi Vanfretti, ALSETLab (formerly SmarTS Lab) and contributors.
BSD 3-Clause License, see the LICENSE file of OpenIPSL.
*/
#include <math.h>
#include <stddef.h>

#include "ieee_cigre_export.h"

typedef struct StatesModelInputs {
    real64_T u;
} StatesModelInputs;

typedef struct StatesModelOutputs {
    real64_T y;
} StatesModelOutputs;

typedef struct StatesModelParameters {
    real64_T gain;
} StatesModelParameters;

static IEEE_Cigre_DLLInterface_Signal StatesModelInputSignals[] = {
    {"u", "test input", "-", IEEE_Cigre_DLLInterface_DataType_real64_T, 1}
};

static IEEE_Cigre_DLLInterface_Signal StatesModelOutputSignals[] = {
    {"y", "sum of the states", "-", IEEE_Cigre_DLLInterface_DataType_real64_T, 1}
};

static IEEE_Cigre_DLLInterface_Parameter StatesModelParameterInfo[] = {
    {"gain", "Test", "gain of the double sum", "-", IEEE_Cigre_DLLInterface_DataType_real64_T, 1,
     {.Real64_Val = 2.0}, {.Real64_Val = -100.0}, {.Real64_Val = 100.0}}
};

static IEEE_Cigre_DLLInterface_Model_Info StatesModelInfo = {
    .DLLInterfaceVersion = {1, 1, 0, 0},
    .ModelName = "StatesTest",
    .ModelVersion = "1.0",
    .ModelDescription = "Test model with double, float and int states (OpenIPSL C tests only)",
    .GeneralInformation = "OpenIPSL",
    .ModelCreated = "2026-12-18",
    .ModelCreator = "OpenIPSL",
    .ModelLastModifiedDate = "2026-12-18",
    .ModelLastModifiedBy = "OpenIPSL",
    .ModelModifiedComment = "",
    .ModelModifiedHistory = "",
    .FixedStepBaseSampleTime = 0.001,
    .EMT_RMS_Mode = 3,
    .NumInputPorts = 1,
    .InputPortsInfo = StatesModelInputSignals,
    .NumOutputPorts = 1,
    .OutputPortsInfo = StatesModelOutputSignals,
    .NumParameters = 1,
    .ParametersInfo = StatesModelParameterInfo,
    .NumIntStates = 2,
    .NumFloatStates = 1,
    .NumDoubleStates = 2
};

IEEE_CIGRE_EXPORT const IEEE_Cigre_DLLInterface_Model_Info* IEEE_CIGRE_CALL Model_GetInfo(void)
{
    return &StatesModelInfo;
}

IEEE_CIGRE_EXPORT int32_T IEEE_CIGRE_CALL Model_CheckParameters(IEEE_Cigre_DLLInterface_Instance* instance)
{
    (void)instance;
    return IEEE_Cigre_DLLInterface_Return_OK;
}

IEEE_CIGRE_EXPORT int32_T IEEE_CIGRE_CALL Model_Initialize(IEEE_Cigre_DLLInterface_Instance* instance)
{
    const StatesModelOutputs* outputs = (const StatesModelOutputs*)instance->ExternalOutputs;
    instance->DoubleStates[0] = 0.0;
    instance->DoubleStates[1] = 0.0;
    instance->FloatStates[0] = 0.0f;
    instance->IntStates[0] = (int32_T)floor(outputs->y + 0.5);
    instance->IntStates[1] = 0;
    return IEEE_Cigre_DLLInterface_Return_OK;
}

IEEE_CIGRE_EXPORT int32_T IEEE_CIGRE_CALL Model_Outputs(IEEE_Cigre_DLLInterface_Instance* instance)
{
    const StatesModelInputs* inputs = (const StatesModelInputs*)instance->ExternalInputs;
    const StatesModelParameters* parameters = (const StatesModelParameters*)instance->Parameters;
    StatesModelOutputs* outputs = (StatesModelOutputs*)instance->ExternalOutputs;
    double u = inputs->u;
    instance->DoubleStates[0] += parameters->gain * u;
    instance->FloatStates[0] += (real32_T)u;
    instance->IntStates[0] += 1;
    outputs->y = instance->DoubleStates[0] + instance->DoubleStates[1] + (double)instance->FloatStates[0]
                 + (double)instance->IntStates[0] + (double)instance->IntStates[1];
    instance->DoubleStates[1] = u;
    instance->IntStates[1] = (u > 0.0) ? 1 : ((u < 0.0) ? -1 : 0);
    return IEEE_Cigre_DLLInterface_Return_OK;
}

IEEE_CIGRE_EXPORT int32_T IEEE_CIGRE_CALL Model_Terminate(IEEE_Cigre_DLLInterface_Instance* instance)
{
    (void)instance;
    return IEEE_Cigre_DLLInterface_Return_OK;
}

IEEE_CIGRE_EXPORT int32_T IEEE_CIGRE_CALL Model_PrintInfo(void)
{
    return IEEE_Cigre_DLLInterface_Return_OK;
}
