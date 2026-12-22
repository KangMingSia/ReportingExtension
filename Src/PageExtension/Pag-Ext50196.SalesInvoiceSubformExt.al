pageextension 50196 "Sales Invoice Subform Ext" extends "Sales Invoice Subform"
{
    layout
    {
        modify("Unit Price")
        {
            trigger OnAfterValidate()
            var
                SalesReceivablesSetup: Record "Sales & Receivables Setup";
            begin
                SalesReceivablesSetup.CheckMinimumUnitPrice(Rec);
            end;
        }
    }
}