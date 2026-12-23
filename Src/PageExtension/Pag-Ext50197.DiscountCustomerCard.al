pageextension 50197 "Discount Customer Card" extends "Customer Card"
{
    layout
    {
        addafter("Credit Limit (LCY)")
        {
            field("Enable Discount Control"; Rec."Enable Discount Control")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether discount control is enabled for this customer.';
            }

            field("Max. Discount %"; Rec."Max. Discount %")
            {
                ApplicationArea = All;
                Editable = Rec."Enable Discount Control";
                ToolTip = 'Specifies the maximum combined line and invoice discount allowed for this customer.';
                trigger OnValidate()
                begin
                    CurrPage.SaveRecord();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

