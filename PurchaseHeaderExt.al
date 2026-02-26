tableextension 50200 PurchasesPayablesSetupExt extends "Purchases & Payables Setup"
{
    fields
    {
        field(50200; "Copy Vendor Comments to Order"; Boolean)
        {
            Caption = 'Copy Comments from Vendor to Order';
            InitValue = true;
        }
    }
}

pageextension 50200 PurchasesPayablesSetupExt extends "Purchases & Payables Setup"
{
    layout
    {
        addbefore("Copy Comments Order to Invoice")
        {
            field("Copy Vendor Comments to Order"; Rec."Copy Vendor Comments to Order")
            {
                ApplicationArea = All;
                ToolTip = 'If this field is checked, the comments from the vendor card will be copied to the purchase order header.';
            }
        }
    }
}

tableextension 50201 PurchaseHeaderExt extends "Purchase Header"
{
    fields
    {
        modify("Buy-from Vendor No.")
        {
            trigger OnAfterValidate()
            begin
                if PurchasesPayablesSetup.Get() then
                    if PurchasesPayablesSetup."Copy Vendor Comments to Order" then
                        CopyCommentsFromVendorToPurchaseHeader();
            end;
        }
    }
    trigger OnAfterInsert()
    begin
        if PurchasesPayablesSetup.Get() then
            if PurchasesPayablesSetup."Copy Vendor Comments to Order" then
                CopyCommentsFromVendorToPurchaseHeader();
    end;

    var
        PurchasesPayablesSetup: Record "Purchases & Payables Setup";

    local procedure CopyCommentsFromVendorToPurchaseHeader()
    var
        CommentLine: Record "Comment Line";
        PurchaseCommentLine: Record "Purch. Comment Line";
    begin
        if Rec."Buy-from Vendor No." = '' then
            exit;
        PurchaseCommentLine.Reset();
        PurchaseCommentLine.SetRange("Document Type", Rec."Document Type");
        PurchaseCommentLine.SetRange("No.", Rec."No.");
        if PurchaseCommentLine.IsEmpty() then begin
            CommentLine.Reset();
            CommentLine.SetRange("Table Name", Enum::"Comment Line Table Name"::Vendor);
            CommentLine.SetRange("No.", Rec."Buy-from Vendor No.");
            if CommentLine.FindSet() then
                repeat
                    PurchaseCommentLine.Init();
                    PurchaseCommentLine."Document Type" := Rec."Document Type";
                    PurchaseCommentLine."No." := Rec."No.";
                    PurchaseCommentLine."Line No." := CommentLine."Line No.";
                    PurchaseCommentLine.Date := CommentLine.Date;
                    PurchaseCommentLine.Comment := CommentLine.Comment;
                    PurchaseCommentLine.Insert();
                until CommentLine.Next() = 0;
        end;
    end;
}
