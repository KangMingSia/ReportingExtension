codeunit 50019 "Discount Control"
{
    procedure CheckEditedLine(SalesLine: Record "Sales Line")
    var
        MaxPct: Decimal;
        Precision: Decimal;
    begin
        if SalesLine.IsTemporary() or (SalesLine.Type <> SalesLine.Type::Item) or
           (SalesLine."No." = '') or (SalesLine."Document No." = '') then
            exit;
        if not IsActive(SalesLine."Document Type") then
            exit;
        if not ReadPolicy(SalesLine."Sell-to Customer No.", SalesLine."Currency Code", MaxPct, Precision) then
            exit;
        CheckItem(SalesLine, MaxPct, Precision);
    end;

    procedure CheckAllocation(CurrentLine: Record "Sales Line")
    var
        Header: Record "Sales Header";
    begin
        if CurrentLine.IsTemporary() or (CurrentLine."Document No." = '') then
            exit;
        Header.Get(CurrentLine."Document Type", CurrentLine."Document No.");
        CheckDocument(Header);
    end;

    procedure CheckDocument(Header: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        MaxPct: Decimal;
        Precision: Decimal;
    begin
        if Header.IsTemporary() then
            exit;
        if not IsActive(Header."Document Type") then
            exit;
        SalesLine.SetRange("Document Type", Header."Document Type");
        SalesLine.SetRange("Document No.", Header."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetFilter("No.", '<>%1', '');
        if not SalesLine.FindSet() then
            exit;
        if not ReadPolicy(Header."Sell-to Customer No.", Header."Currency Code", MaxPct, Precision) then
            exit;
        repeat
            CheckItem(SalesLine, MaxPct, Precision);
        until SalesLine.Next() = 0;
    end;

    local procedure IsActive(DocType: Enum "Sales Document Type"): Boolean
    var
        Setup: Record "Sales & Receivables Setup";
    begin
        if not (DocType in [DocType::Order, DocType::Invoice]) then
            exit(false);
        Setup.Get();
        exit((Setup."Discount Control Start Date" <> 0D) and
             (Today() >= Setup."Discount Control Start Date"));
    end;

    local procedure ReadPolicy(CustomerNo: Code[20]; CurrencyCode: Code[10]; var MaxPct: Decimal; var Precision: Decimal): Boolean
    var
        Cust: Record Customer;
        Curr: Record Currency;
        GLSetup: Record "General Ledger Setup";
        InvalidLimitErr: Label 'Check Max. Discount % for customer %1. Enter a value between 0 and 100.';
    begin
        Cust.Get(CustomerNo);
        if not Cust."Enable Discount Control" then
            exit(false);

        // An enabled customer with a zero limit cannot receive discounts.
        MaxPct := Cust."Max. Discount %";
        if (MaxPct < 0) or (MaxPct > 100) then
            Error(InvalidLimitErr, CustomerNo);
        if CurrencyCode = '' then begin
            GLSetup.Get();
            GLSetup.TestField("Amount Rounding Precision");
            Precision := GLSetup."Amount Rounding Precision";
        end else begin
            Curr.Get(CurrencyCode);
            Curr.TestField("Amount Rounding Precision");
            Precision := Curr."Amount Rounding Precision";
        end;
        exit(true);
    end;

    local procedure CheckItem(SalesLine: Record "Sales Line"; MaxPct: Decimal; Precision: Decimal)
    var
        Gross: Decimal;
        Discount: Decimal;
        Allowed: Decimal;
        LimitErr: Label 'Item %1, line %2 on %3 exceeds the customer limit of %4%. Line discount: %5%. Combined discount amount: %6. Maximum amount: %7. Reduce the discount or request a higher limit on the Customer Card.';
    begin
        // Keep all amounts on the sales line's own price/VAT basis.
        Gross := Round(SalesLine.Quantity * SalesLine."Unit Price", Precision);
        Discount := SalesLine."Line Discount Amount" + SalesLine."Inv. Discount Amount";
        if Gross < 0 then
            Discount := -Discount;
        if Gross = 0 then
            Discount := Abs(Discount);
        Allowed := Round(Abs(Gross) * MaxPct / 100, Precision);
        // Also check the entered percentage on small lines where cents round away.
        if (SalesLine."Line Discount %" > MaxPct) or (Discount > Allowed) then
            Error(LimitErr, SalesLine."No.", SalesLine."Line No.", SalesLine."Document No.",
                MaxPct, SalesLine."Line Discount %", Discount, Allowed);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure CheckReleasedDocument(var SalesHeader: Record "Sales Header")
    begin
        CheckDocument(SalesHeader);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostSalesDoc', '', false, false)]
    local procedure CheckBeforePosting(var SalesHeader: Record "Sales Header")
    begin
        CheckDocument(SalesHeader);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnBeforePostLines', '', false, false)]
    local procedure CheckBeforeLines(SalesHeader: Record "Sales Header")
    begin
        CheckDocument(SalesHeader);
    end;
}
