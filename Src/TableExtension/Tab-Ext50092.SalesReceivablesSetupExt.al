tableextension 50092 "Sales Receivables Setup Ext" extends "Sales & Receivables Setup"
{
    fields
    {
        field(50092; "Min. Price Effective Date"; Date)
        {
            Caption = 'Minimum Price Effective Date';
            DataClassification = CustomerContent;
        }
        field(50093; "Discount Control Start Date"; Date)
        {
            Caption = 'Discount Control Effective Date';
            DataClassification = CustomerContent;
        }
    }

    procedure CheckMinimumUnitPrice(SalesLine: Record "Sales Line")
    var
        Item: Record Item;
        MinUnitPriceErr: Label 'You cannot set the unit price below %1 for Item %2.';
    begin
        if not Rec.Get() then
            exit;

        if Rec."Min. Price Effective Date" = 0D then
            exit;

        if Today() < Rec."Min. Price Effective Date" then
            exit;

        if SalesLine.Type <> SalesLine.Type::Item then
            exit;

        if not Item.Get(SalesLine."No.") then
            exit;

        if Item."Unit Price" = 0 then
            exit;

        if SalesLine."Unit Price" < Item."Unit Price" then
            Error(MinUnitPriceErr, Item."Unit Price", Item."No.");
    end;
}