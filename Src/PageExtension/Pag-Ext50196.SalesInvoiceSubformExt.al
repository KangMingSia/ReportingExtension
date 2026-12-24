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
        modify("Line Discount %")
        {
            trigger OnAfterValidate()
            var
                DiscountControl: Codeunit "Discount Control";
            begin
                DiscountControl.CheckEditedLine(Rec);
            end;
        }

        modify("Line Discount Amount")
        {
            trigger OnAfterValidate()
            var
                DiscountControl: Codeunit "Discount Control";
            begin
                DiscountControl.CheckEditedLine(Rec);
            end;
        }

        modify("Line Amount")
        {
            trigger OnAfterValidate()
            var
                DiscountControl: Codeunit "Discount Control";
            begin
                DiscountControl.CheckEditedLine(Rec);
            end;
        }

        modify("Invoice Discount Amount")
        {
            trigger OnAfterValidate()
            var
                DiscountControl: Codeunit "Discount Control";
            begin
                DiscountControl.CheckAllocation(Rec);
            end;
        }

        modify("Invoice Disc. Pct.")
        {
            trigger OnAfterValidate()
            var
                DiscountControl: Codeunit "Discount Control";
            begin
                DiscountControl.CheckAllocation(Rec);
            end;
        }
    }
}