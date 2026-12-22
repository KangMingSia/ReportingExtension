pageextension 50194 "Sales Receivables Setup Ext" extends "Sales & Receivables Setup"
{
    layout
    {
        addlast(General)
        {
            field("Min. Price Effective Date"; Rec."Min. Price Effective Date")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the effective date from which users cannot enter a unit price lower than the item unit price.';
            }
        }
    }
}