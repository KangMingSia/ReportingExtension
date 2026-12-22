tableextension 50093 "Discount Customer" extends Customer
{
    fields
    {
        field(50093; "Max. Discount %"; Decimal)
        {
            Caption = 'Max. Discount %';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
            MinValue = 0;
            MaxValue = 100;
        }
        field(50094; "Enable Discount Control"; Boolean)
        {
            Caption = 'Enable Discount Control';
            DataClassification = CustomerContent;
            InitValue = false;
        }
    }
}
