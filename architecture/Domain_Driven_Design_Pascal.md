# Skill: Domain-Driven Design in Object Pascal / การออกแบบโดยขับเคลื่อนด้วยโดเมนในภาษาอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Structuring complex enterprise desktop applications in Object Pascal using Domain-Driven Design (DDD) principles. Defining Bounded Contexts, Aggregates, Entities, and Value Objects. / การจัดโครงสร้างแอปพลิเคชันเดสก์ท็อประดับองค์กรในภาษา Object Pascal โดยใช้หลักการ Domain-Driven Design (DDD) การแบ่งขอบเขตเนื้อหา (Bounded Contexts) ตลอดจนการระบุ Aggregates, Entities และ Value Objects

---

## Purpose / วัตถุประสงค์
To align software design with business domain models, isolate the core domain logic from framework complexities (such as databases and UI libraries), and reduce state errors by establishing clear boundaries and invariants for aggregates.

เพื่อออกแบบสถาปัตยกรรมซอฟต์แวร์ให้สอดรับกับความต้องการทางธุรกิจ ป้องกันไม่ให้ตรรกะธุรกิจหลักปนเปื้อนกับรายละเอียดทางเทคนิค เช่น ไลบรารีการจัดการหน้าจอ (UI) หรือฐานข้อมูล และช่วยลดโอกาสการเกิดข้อผิดพลาดในการจัดเก็บข้อมูลผ่านขอบเขตของ Aggregate

## When to Use / ควรใช้เมื่อใด
- In complex applications where business logic has many overlapping rules and conditions.
- When you want to keep the core domain model database-agnostic.
- When establishing clear software components representing different business sub-domains (e.g., Inventory, Sales, Billing).
- ในโปรเจกต์ขนาดใหญ่ที่ตรรกะธุรกิจมีความซับซ้อน มีเงื่อนไขการทำงานซ้อนทับกันหลายประการ
- เมื่อต้องการรักษาความถูกต้องและคงอยู่ของกฎทางธุรกิจ โดยไม่ต้องขึ้นตรงกับความซับซ้อนของคำสั่ง SQL หรือตารางฐานข้อมูล
- เมื่อต้องการแบ่งโมดูลแอปพลิเคชันออกตามกลุ่มแผนกของธุรกิจจริง (เช่น คลังสินค้า, งานขาย, ระบบออกบิล)

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. DDD Components in Pascal / องค์ประกอบของ DDD ในภาษาปาสคาล
- **Entities**: Objects that possess a unique identity that runs through time (e.g., a `TCustomer` with an ID).
- **Value Objects**: Immutable objects defined solely by their attributes, with no identity (e.g., `TMoney` or `TAddress`).
- **Aggregates**: A cluster of domain objects (Entities and Value Objects) treated as a single unit. State changes must go through the **Aggregate Root**.
- **Repositories**: Interfaces used by the application layer to fetch and save Aggregates.

### 2. Implementing Value Objects using Stack-Allocated Records / การทำ Value Objects ด้วยคำสั่ง Record
To minimize heap fragmentation and prevent memory leaks on Windows, model **Value Objects** as `record` structures with methods rather than class objects. Records are stack-allocated and cleaned up automatically.

```pascal
unit uDomainValueObjects;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  // Value Object modeled as a record (Immutable, stack-allocated)
  TMoney = record
  private
    FAmount: Double;
    FCurrency: string;
  public
    constructor Create(AAmount: Double; const ACurrency: string);
    function Add(const AOther: TMoney): TMoney;
    function Equals(const AOther: TMoney): Boolean;
    
    property Amount: Double read FAmount;
    property Currency: string read FCurrency;
  end;

implementation

constructor TMoney.Create(AAmount: Double; const ACurrency: string);
begin
  if AAmount < 0 then
    raise Exception.Create('Amount cannot be negative');
  FAmount := AAmount;
  FCurrency := ACurrency;
end;

function TMoney.Add(const AOther: TMoney): TMoney;
begin
  if FCurrency <> AOther.FCurrency then
    raise Exception.Create('Currency mismatch');
  Result := TMoney.Create(FAmount + AOther.Amount, FCurrency);
end;

function TMoney.Equals(const AOther: TMoney): Boolean;
begin
  Result := (FAmount = AOther.Amount) and (FCurrency = AOther.Currency);
end;

end.
```

### 3. Implementing Aggregates (Domain Entities) / การสร้างและควบคุม Aggregate
The aggregate root ensures business rules (invariants) are satisfied. All changes inside the aggregate must go through the root class.

```pascal
unit uOrderAggregate;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Generics.Collections, uDomainValueObjects;

type
  TOrderItem = class
  private
    FProductId: string;
    FPrice: TMoney;
    FQuantity: Integer;
  public
    constructor Create(const AProductId: string; const APrice: TMoney; AQty: Integer);
    property Price: TMoney read FPrice;
    property Quantity: Integer read FQuantity;
  end;

  // Aggregate Root
  TOrder = class
  private
    FId: string;
    FItems: TObjectList; // TObjectList manages the lifetime of TOrderItem
    FStatus: string;
  public
    constructor Create(const AId: string);
    destructor Destroy; override;
    
    procedure AddItem(const AProductId: string; const APrice: TMoney; AQty: Integer);
    function CalculateTotal: TMoney;
    
    property Id: string read FId;
    property Status: string read FStatus;
  end;

implementation

{ TOrderItem }
constructor TOrderItem.Create(const AProductId: string; const APrice: TMoney; AQty: Integer);
begin
  FProductId := AProductId;
  FPrice := APrice;
  FQuantity := AQty;
end;

{ TOrder }
constructor TOrder.Create(const AId: string);
begin
  FId := AId;
  FItems := TObjectList.Create(True); // OwnsObjects = True (Automatic deletion of items)
  FStatus := 'DRAFT';
end;

destructor TOrder.Destroy;
begin
  FItems.Free;
  inherited Destroy;
end;

procedure TOrder.AddItem(const AProductId: string; const APrice: TMoney; AQty: Integer);
begin
  if FStatus <> 'DRAFT' then
    raise Exception.Create('Cannot modify a finalized order');
  if AQty <= 0 then
    raise Exception.Create('Quantity must be greater than zero');
    
  FItems.Add(TOrderItem.Create(AProductId, APrice, AQty));
end;

function TOrder.CalculateTotal: TMoney;
var
  Total: TMoney;
  ItemObj: TObject;
  Item: TOrderItem;
begin
  Total := TMoney.Create(0, 'THB');
  for ItemObj in FItems do
  begin
    Item := TOrderItem(ItemObj);
    Total := Total.Add(TMoney.Create(Item.Price.Amount * Item.Quantity, Item.Price.Currency));
  end;
  Result := Total;
end;

end.
```

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt format to guide the AI model in writing DDD Aggregate Roots and stack-allocated Value Objects:

```text
Please write an Object Pascal domain layer entity representing [Entity Name] as an Aggregate Root.
Ensure that:
1. Value Objects like [Value Object Name] are implemented as stack-allocated records with methods to avoid memory leak risks and heap allocation overhead.
2. Invariants and business rules are enforced inside methods (e.g. AddItem checks state and quantity).
3. Collection fields are managed internally using TObjectList, with proper lifetime management (destructor Destroy override calling .Free on lists).
4. Code is clean and compiles under {$mode objfpc}{$H+}.

Aggregates to design:
[Describe your business Aggregate requirements here]
```

---

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **For Modeling Aggregates and Invariants (การออกแบบโมเดลและกฎความถูกต้อง)**: Use **Gemini 1.5 Pro** / **Gemini 2.0 Pro**. High reasoning capacity is necessary to establish domain invariant checks, manage entity identities, and model bounded contexts correctly.
- **For Writing Value Object Records (การเขียนโค้ดบันทึกค่าทั่วไป)**: Use **Gemini 1.5 Flash** / **Gemini 2.0 Flash**. Writing helper methods for simple record types (`TMoney`, `TAddress`) is fast and requires fewer cognitive tokens.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ

### Test Case: Validating Domain Invariants / กรณีทดสอบ: การทดสอบกฎธุรกิจของ Aggregate
Compile and execute this unit test code using `FPCUnit` to prove that the aggregate protects its state rules.

```pascal
unit uOrderAggregateTest;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, SysUtils, uOrderAggregate, uDomainValueObjects;

type
  TOrderAggregateTest = class(TTestCase)
  published
    procedure TestDraftOrderCalculation;
    procedure TestNegativeQuantityRestriction;
  end;

implementation

procedure TOrderAggregateTest.TestDraftOrderCalculation;
var
  Order: TOrder;
  Price100: TMoney;
begin
  Order := TOrder.Create('ORD-001');
  try
    Price100 := TMoney.Create(100.0, 'THB');
    Order.AddItem('PROD-01', Price100, 2);
    Order.AddItem('PROD-02', TMoney.Create(50.0, 'THB'), 1);
    
    AssertEquals('Total should be 250.0', 250.0, Order.CalculateTotal.Amount);
  finally
    Order.Free; // Automatically cleans up internal items list
  end;
end;

procedure TOrderAggregateTest.TestNegativeQuantityRestriction;
var
  Order: TOrder;
  Price100: TMoney;
  ExpectedExceptionThrown: Boolean;
begin
  Order := TOrder.Create('ORD-002');
  Price100 := TMoney.Create(100.0, 'THB');
  ExpectedExceptionThrown := False;
  try
    try
      Order.AddItem('PROD-01', Price100, -1);
    except
      on E: Exception do
        ExpectedExceptionThrown := True;
    end;
    AssertTrue('Should throw exception on negative quantity', ExpectedExceptionThrown);
  finally
    Order.Free;
  end;
end;

initialization
  RegisterTest(TOrderAggregateTest);
end.
```

---

## Constraints / ข้อจำกัด
- **Record Limitations / ข้อจำกัดของโครงสร้าง Record**: Pascal records do not support inheritance. If polymorphism is required for a domain component, use a `class` structure, but remember to register its destruction within its parent Aggregate Root.
- **Strict Isolation / การแยกส่วนที่เป็นอิสระ**: Domain units must NEVER reference infra/database packages or Lazarus Form files. This maintains database-independence.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A completely isolated domain model that compile-checks all business rules on the stack and heap, running without dependencies on database instances or GUI libraries.
