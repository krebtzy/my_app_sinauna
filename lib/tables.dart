import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_drawer.dart';
import 'constants.dart';
import 'package:flutter/services.dart';
import 'widget/modals.dart';
import 'print/print.dart'; 
import 'print/print_bill.dart'; 
import 'print/print_img.dart'; 
import 'globals.dart';
import 'package:another_flushbar/flushbar.dart';

import 'package:my_app/print/printer_service.dart'; 

class Tables extends StatefulWidget {
  @override
  _TablesState createState() => _TablesState();
}

class _TablesState extends State<Tables> {
  dynamic table = [];
  dynamic isLoading = true;

  dynamic? paidsales;
  dynamic? unpaidsales;

  Future<void> fetchtable() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/table').replace(queryParameters: {
      'userid': globalUserData['id'].toString(),
  }));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          table = data['table'] ?? [];
          paidsales = data['paid'] ?? '0';
          unpaidsales = data['unpaid'] ?? '0';
          isLoading = false;
        });
      } else {
        _handleFetchError();
      }
    } catch (e) {
      _handleFetchError();
    }
  }

  void _handleFetchError() {
    setState(() {
      table = [];
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchtable();
  }

  @override
  Widget build(BuildContext context) {
    dynamic screenWidth = MediaQuery.of(context).size.width;
    dynamic crossAxisCount = screenWidth < 600 ? 5 : 7;

    return Scaffold(
      appBar: AppBar(
          title:  Stack(
        alignment: Alignment.center,
    children: [
        Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Table',
          style: TextStyle(fontSize: 16),
        ),
      ),
      Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Paid :', style: TextStyle(fontSize: 11, ), ),
            Text(
             ' ${paidsales?.toString() ?? "0.00"} ',
              style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
            ),
            Text('| Unpaid :', style: TextStyle(fontSize: 11, ), ),
            Text(
             ' ${unpaidsales?.toString() ?? "0.00"}',
              style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ],
  ),
 ),




      
      drawer: AppDrawer(),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : table.isEmpty
              ? Center(child: Text('No tables found'))
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: table.length,
                    itemBuilder: (context, index) {
                      final tableItem = table[index];
                      final status = tableItem['status'];
                      final bool isOccupied = status != null && status.toString() == '1';
                      final boxColor = isOccupied ? Colors.red : Colors.green;

                      return GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => TableModal(
                              tableID: tableItem['id'],
                              tableName: tableItem['name'],
                              tableStatus: tableItem['status'],
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: boxColor,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(8),
                          child: Center(
                            child: Text(
                              tableItem['name'] ?? 'No Name',
                              style: TextStyle(fontSize: 10, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}




class TableModal extends StatefulWidget {
  final dynamic tableID;
  final dynamic tableName;
  final dynamic tableStatus;

  const TableModal({super.key, required this.tableID, required this.tableName, required this.tableStatus});

  @override
  State<TableModal> createState() => _TableModalState();
}

class _TableModalState extends State<TableModal> {
  dynamic isLoading = true;
  dynamic ordered = [];
  dynamic trans;
 
  dynamic selectedsenior;
  dynamic selectedDiscount;
  dynamic selectedSC;
  dynamic transactionId; 
  dynamic tableID = 0; 
  dynamic numberofpax = 0;
  

  Map<dynamic, bool> checkedItems = {};
  bool isVatChecked = false;

  dynamic? settings;
  dynamic? settingstax;
 
  final TextEditingController paxController = TextEditingController(text: '1');



  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final uri = Uri.parse('$baseUrl/ordereditem')
        .replace(queryParameters: {
      'tableID': widget.tableID.toString(),
    });

    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final data = json.decode(res.body);
      ordered = data['ordered'] ?? [];
      trans = data['trans'] ?? {};


      selectedsenior = double.tryParse(trans['customer_with_discount'].toString()) ?? 0.0;
      selectedDiscount = double.tryParse(trans['owner_discount_percent'].toString()) ?? 0.0;
      selectedSC = double.tryParse(trans['sc_percent'].toString()) ?? 0.0;
      transactionId = int.tryParse(trans['id'].toString()) ?? 0.0;
      tableID = int.tryParse(trans['table'].toString()) ?? 0;
      numberofpax = int.tryParse(trans['total_customer'].toString()) ?? 0;

      settingstax = int.tryParse(trans['is_vat'].toString()) ?? 0;
      isVatChecked = settingstax == 1;

      //  if (settingstax == 1)
      //  {
      //   isVatChecked = true;
      //  }
      //  else
      //  {
      //    isVatChecked = false;
      //  }
      
    
      

      setState(() {
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }


Future<void> _sendsettingstaxToAPI(bool isChecked, dynamic transactionId) async {
    setState(() => isLoading = true);
  final url = Uri.parse('$baseUrl/settingstax').replace(queryParameters: {
    'isChecked': isChecked.toString(),
     'transactionId': transactionId.toString(),
  });

    final response = await http.get(url);
    if (response.statusCode == 200) {
      print("Success");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}


Future<void> _sendCheckedStatusToAPI(dynamic itemId, bool isChecked, String source, dynamic transactionId) async {
    setState(() => isLoading = true);
  final url = Uri.parse('$baseUrl/complementary').replace(queryParameters: {
    'id': itemId.toString(),
    'isChecked': isChecked.toString(),
    'source': source,
    'transactionId': transactionId.toString(),
  });

    final response = await http.get(url);
    if (response.statusCode == 200) {
      print(" $itemId, $isChecked");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}



Future<void> _openTable(dynamic tableID) async {
    setState(() => isLoading = true);
   final url = Uri.parse('$baseUrl/opentable').replace(queryParameters: {
    'tableID': tableID.toString(),
  });

  final response = await http.get(url);
    if (response.statusCode == 200) {
      print(" $tableID");
    } else {
      print(" $tableID ");
    }
      setState(() => isLoading = false);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Tables()));
}

  





Future<void> _updateQuantity(int id, String action, dynamic transactionId) async {
  setState(() => isLoading = true);
  final uri = Uri.parse('$baseUrl/updateTableQuantity')
      .replace(queryParameters: {
        'id': id.toString(), 
        'action': action,
        'transactionId': transactionId.toString(),
        });

  
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      print("success");
    } else {
      print("failed");
    }
     setState(() => isLoading = false);
 
}



Future<void> changeQuantity(dynamic itemId, String action, dynamic transactionId) async {
  if (action == 'decrease') {
    setState(() {
      final item = ordered.firstWhere((item) => item['id'] == itemId);
      final currentQty = double.tryParse(item['quantity'].toString()) ?? 1;
      final totalamount = int.tryParse(item['amount'].toString()) ?? 0;
      final eachprice = double.tryParse(item['price'].toString()) ?? 0;


      if (currentQty > 1) {
        item['quantity'] = currentQty - 1;
        item['amount'] = totalamount - eachprice;
         _updateQuantity(itemId, action, transactionId);
      }
      else{
        
      }
    });
  } else if (action == 'remove') {
    setState(() {
      ordered.removeWhere((item) => item['id'] == itemId);
      print("Ordered length: ${ordered.length}");
    });
     _updateQuantity(itemId, action, transactionId);
  }

  
}




  //-----------------------------compute
dynamic computeAll() {
  // Declare once
  double subtotal = 0.0;
  double discount = 0.0;
  double net = 0.0;
  double seniorDiscount = 0.0;
  double serviceCharge = 0.0;
  double total = 0.0;
  double vatExempt = 0.0;
  double lessVat = 0.0;
  double subtotalWithoutDiscount = 0.0;
  double vatSales = 0.0;
  double vat = 0.0;
  double deduction = 0.0;
  double scRate = 0.0;

  for (var item in ordered) {
    final dynamic itemId = item['id'];
    if ((checkedItems[itemId] ?? (item['type'] == 1)) == true) continue;

    final price = double.tryParse(item['price'].toString()) ?? 0.0;
    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
    subtotal += price * quantity;
  }
  final sccheck = tableID;
  final noOfPax = numberofpax ?? 0;
  final selectsenior = selectedsenior ?? 0;

  final discountRate = (selectedDiscount ?? 0.0) / 100;
  discount = discountRate * subtotal;

  final bool isVat = isVatChecked ?? (settingstax == "1");

  if (sccheck != 1) {
  scRate = (selectedSC ?? 0.0) / 100;
}

  


if (isVat) {
    // VAT computation
    net = ((subtotal- discount.toInt()) / 1.12).roundToDouble(); 
    vatExempt = (noOfPax == 0) ? 0.0 : (net / noOfPax) * selectsenior;
    seniorDiscount = 0.2 * vatExempt;
    lessVat = vatExempt * 0.12;
    subtotalWithoutDiscount = subtotal - (seniorDiscount.toInt() + lessVat.toInt());
   if(discountRate > 0 && selectsenior == 0)
    {
    serviceCharge = net * scRate;
    }
    else 
    {
    serviceCharge = subtotalWithoutDiscount * scRate;
    }
    vatSales = net - vatExempt.toInt();
    vat = vatSales * 0.12;
    deduction = lessVat + discount + seniorDiscount.toInt();
    total = subtotal + serviceCharge - deduction.toInt();
  }

    else {
    // Non-VAT computation
    net = subtotal - discount.toInt();  // 342
    seniorDiscount = (noOfPax == 0) ? 0.0 : (0.2 * selectsenior) * (net / noOfPax);  //34.2
    serviceCharge = subtotal * scRate;  //38  
    total = (net - seniorDiscount.toInt()) + serviceCharge.toInt();
  
  } 

  return {
  'subtotal': subtotal.toInt(),
  'discount': discount.toInt(),
  'seniorDiscount': seniorDiscount.toInt(),
  'serviceCharge': serviceCharge.toInt(),
  'total': total.toInt(),
  'net': net.toInt(),
  'vat': vat.toInt(),
  'vatExempt': vatExempt.toInt(),
  'lessVat': lessVat.toInt(),
  'vatSales': vatSales.toInt(),
  'deduction': deduction.toInt(),
  };
}



//---------------------------------

  double getSubtotal() {
  double subtotal = 0.0;

  for (var item in ordered) {
     final dynamic itemId = item['id'];
   if ((checkedItems[itemId] ?? (item['type'] == 1)) == true) continue;
    final price = double.tryParse(item['amount'].toString()) ?? 0;
    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
    subtotal += price * quantity;
  
  }
  return subtotal;
}

  double getvat() {
   final vat = getSubtotal();
    return vat * (1 - 1 / 1.2); // 20% VAT
}

getsenior() {
  dynamic seniorval = 0;
  seniorval = selectedsenior ?? 0;
  return seniorval;
}


  getDiscountDisplay() {
  double getDiscountDisplay = 0;
  getDiscountDisplay = selectedDiscount  ?? 0;
  return getDiscountDisplay;
}

getSCDisplay() {
  double getsc = 0;
  getsc =  selectedSC  ?? 0;
  return getsc;
}






  @override
Widget build(BuildContext context) {
  final result = computeAll();
  return Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: SizedBox(
      width: 400,
       height: (transactionId == null ) ? 350 : 700,
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header: Table Name + Action Buttons
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${widget.tableName}',
                        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                      ),
                      
                   if (ordered.length > 0)
                   
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child:  Row(
                        children: [
                         TextButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => PaymentModal(
                                selectedTableID: tableID,         
                                transactionId: transactionId,                 
                                totalAmount: result['total'] ?? 0,                      
                                onSubmit: (Map<String, double> result) {
                                  print('Submitted MOPs: $result');
                                  // You can send this to your API or update your state
                                },
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.green,
                            side: const BorderSide(color: Colors.black),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          child: const Text(
                            'Mark as Paid',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                          const SizedBox(width: 6),
                          TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      setState(() => isLoading = true);
                                      try {
                                        await PrinterBillService.printbillReceipt(context, tableID);
                                      } catch (e) {
                                        print("Print failed: $e");
                                        // Optionally show error with ScaffoldMessenger
                                      } finally {
                                        setState(() => isLoading = false);
                                      }
                                  },
                              style: TextButton.styleFrom(
                                side: const BorderSide(color: Colors.black),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 12,
                                      width: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                                    )
                                  : const Text(
                                      'Print Bill',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black),
                                    ),
                            ),

                        ],
                      ), 
                     ), //end of mark as paid\
                    
                    ],
                  ),
                ),

                const Divider(),

                // Transaction Number and Status
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 7.0, vertical: 4.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Row( 
                      children: [
                       Text(
                        (ordered.isNotEmpty && trans?['number'] != null)
                            ? '${trans!['number']}'
                            : 'No Transaction',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                        const SizedBox(width: 8),
                        Text(
                          '- ${trans?['status'] ?? ''}' ,style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500,
                            color: (trans?['status'] == 'UNPAID')
                                ? Colors.red
                                : (trans?['status'] == 'PAID')
                                    ? Colors.green
                                    : Colors.black,
                          ),
                        ),

                          if(trans?['number'] != null)
                         Container(
                           margin: EdgeInsets.only(left: 8),
                            padding: EdgeInsets.all(2), // control size
                            decoration: BoxDecoration(
                              color: Colors.blue,        // background color
                              borderRadius: BorderRadius.circular(8), // rounded corners
                            ),
                            child: IconButton(
                              icon: Icon(Icons.swap_horiz, color: Colors.white, size: 20),
                              onPressed: () {
                                final tranid = trans['id'];
                                _transfertable(context, tranid );   
                              },
                              padding: EdgeInsets.zero, // remove default padding
                              constraints: BoxConstraints(), // remove default constraints
                            ),
                          )
                      ],
                    ),
                  ),
                ),

                const Divider(thickness: 3.0,),

                // Order List
                Expanded(
                  child: ordered.isEmpty
                      ? const Center(child: Text('No items ordered.'))
                      : ListView.builder(
                          itemCount: ordered.length,
                          itemBuilder: (context, index) {
                            final item = ordered[index];
                            final name = item['menu_name'] ?? 'Unknown Item';
                            final itemId = item['id'];
                            final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
                            final price = double.tryParse(item['price'].toString()) ?? 0;
                            final totalPrice = quantity * price;
                            // final total = price * quantity ;

                           
                            
                            return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0), // tighter

                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Row(
                                mainAxisSize: MainAxisSize.min, // make Row hug its content
                                children: [
                                  Transform.scale(
                                    scale: 0.8, // shrink checkbox
                                    child: Checkbox(
                                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // removes extra touch padding
                                      visualDensity: VisualDensity.compact, // tighter layout
                                        value: checkedItems[itemId] ?? (item['type'] == 1),
                                        onChanged: (bool? value) {
                                        setState(() {
                                          checkedItems[itemId] = value ?? false;
                                          print('Checkbox tapped for item id: $itemId');
                                        });
                                        _sendCheckedStatusToAPI(itemId, value ?? false, 'table', transactionId);
                                      },
                                    ),
                                  ),
                                  Text(
                                    name.toString(),
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),


                             
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text('Qty: ${quantity.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                                      Text('₱${totalPrice.toStringAsFixed(2)}',
                                          style: const TextStyle(fontSize: 14, color: Colors.grey)),

                                      
                                      Row(
                                        children: [
                                          if (globalUserData['role'] == 5 || globalUserData['role'] == 1) 
                                          TextButton(
                                            onPressed: () => changeQuantity(item['id'], 'decrease', transactionId),
                                            style: TextButton.styleFrom(
                                              backgroundColor: Colors.blue,
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            child: const Text(
                                              'Reduce',
                                              style: TextStyle(fontSize: 12, color: Colors.white),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                           if (globalUserData['role'] == 5 || globalUserData['role'] == 1) 
                                          TextButton(
                                            onPressed: () => changeQuantity(item['id'], 'remove', transactionId),
                                            style: TextButton.styleFrom(
                                              backgroundColor: Colors.red,
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            child: const Text(
                                              'Remove',
                                              style: TextStyle(fontSize: 12, color: Colors.white),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Divider(),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                 
                 const Divider(thickness: 3.0),
                  if (ordered.length > 0)
                 Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row (
                            children: [
                          const Text('No of Pax   ', style: TextStyle(fontSize: 18)),
                          InkWell(
                            onTap: () async {
                              final updatedValue = await showDialog<int>(
                              context: context,
                              builder: (context) => EditNumberOfPax(
                              initialValue:  numberofpax,
                              transactionId: transactionId,
                              ),
                            );
                             if (updatedValue != null && updatedValue > 0) {
                                setState(() {
                                  numberofpax = updatedValue;
                                });
                              }
                            },
                            child: Icon(Icons.edit, size: 15),
                          ),
                            ],
                          ),
                        Text('${numberofpax}', style: TextStyle(fontSize: 18)),
                        ],
                      ),
                    ],
                  ),
                 ),

                if (ordered.length > 0)
                const Divider(),
               if (ordered.length > 0)
             
                // Summary Rows
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Subtotal', style: TextStyle(fontSize: 18)),
                          Text('₱${result['subtotal'].toStringAsFixed(2)}', style: TextStyle(fontSize: 18)),
                        ],
                      ),
                        Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                            children: [
                            Text('Vat:', style: TextStyle(fontSize: 16)),
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: isVatChecked,
                                onChanged: (bool? value) {
                                  setState(() {
                                  isVatChecked = value ?? false;
                                    // Optionally call a function like _sendCheckedStatusToAPI()
                                  });
                                  _sendsettingstaxToAPI(value ?? false, transactionId);
                                },
                              ),
                              ),
                            ],
                            ), 
                          Text('₱${result['vat'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                          ],
                        ),
                       Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row (
                              children:[
                              const Text('PWD/SrCitizen: ', style: TextStyle(fontSize: 16)),
                            Text('[${getsenior().toStringAsFixed(0)}]', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              InkWell(
                                  onTap: () {
                                     showDialog
                                     (
                                       context: context,      
                                        builder: (context) => PwdSenior
                                        (
                                          transactionId: transactionId,
                                          onSubmit: (val1) 
                                         { selectedsenior = int.tryParse(val1) ?? 0;
                                            print('Input 1: $val1');   
                                            setState(() {});
                                         },
                                        ),
                                      );                                  
                                  },
                                  child: Icon(Icons.edit, size: 16),
                                ),

                                ],
                              ),
                              Text('₱${result['seniorDiscount'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                            ],
                          ),
                        Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row (
                              children:[
                              const Text('Discount: ', style: TextStyle(fontSize: 16)),
                              Text('[${getDiscountDisplay().toStringAsFixed(0)}%]', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              
                                 InkWell(
                                  onTap: () {
                                     showDialog
                                     (
                                       context: context,      
                                        builder: (context) => DiscountModal
                                        (
                                          transactionId: transactionId,
                                          onSubmit: (discountVal) 
                                         { selectedDiscount = double.tryParse(discountVal) ?? 0.0;
                                            print('Input 1: $discountVal');   
                                            setState(() {});
                                         },
                                        ),
                                      );  
                                   
                                  },
                                  child: Icon(Icons.edit, size: 16),
                                ),                         
                                ],
                              ),
                              Text('₱${result['discount'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                            ],
                          ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                          const Text('Service Charge: ', style: TextStyle(fontSize: 16)),
                          Text('[${getSCDisplay().toStringAsFixed(0)}%]', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              InkWell(
                                  onTap: () {
                                     showDialog
                                     (
                                       context: context,      
                                        builder: (context) => ScModal
                                        (
                                          transactionId: transactionId,
                                          onSubmit: (scval) 
                                         { selectedSC = double.tryParse(scval) ?? 0.0;
                                            print('Input 1: $scval');   
                                            setState(() {});
                                         },
                                        ),
                                      );  
                                   
                                  },
                                  child: Icon(Icons.edit, size: 16),
                                ), 



                            ],
                          ),
                           Text('₱${result['serviceCharge'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                        ],
                      ),
                      
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text('₱${result['total'].toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
                   if (widget.tableStatus != '0' && ordered.length < 1) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                          await _openTable(widget.tableID);
                        },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:  Text(
                            'Open Table',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                    const Divider(),
                  ],
                //  Padding(
                //    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10), 
                //   child: SizedBox(
                //     width: double.infinity,
                //     child: ElevatedButton(
                //       onPressed: () => Navigator.pop(context),
                //       style: ElevatedButton.styleFrom(
                //         backgroundColor: Colors.red,
                //         foregroundColor: Colors.white,
                //         padding: const EdgeInsets.symmetric(vertical: 18),
                //         shape: RoundedRectangleBorder(
                //           borderRadius: BorderRadius.circular(12),
                //         ),
                //       ),
                //       child: const Text(
                //         'Close',
                //         style: TextStyle(fontWeight: FontWeight.bold),
                //       ),
                //     ),
                //   ),
                // ),


                
                // // Close Button
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
    ),
  );
}



  Widget _buildSummaryRow(dynamic label, dynamic value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label.toString(),
              style: TextStyle(
                fontSize: isTotal ? 14 : 12,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              )),
          Text('₱${(value ?? 0).toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: isTotal ? 14 : 12,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }




Future<void> _transfertablenow(dynamic? selectable, dynamic? tranid)  async {
  final uri = Uri.parse('$baseUrl/transfertablenow').replace(queryParameters: {
    'selectable': selectable.toString(),
    'tranid': tranid.toString(),
  });

  final response = await http.get(uri);

if (response.statusCode == 200) {

  Navigator.pop(context); // maybe close another layer

  Future.delayed(Duration(milliseconds: 100), () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Tables()),
    );

    Flushbar(
      messageText: Text(
        'Transfer Successfully',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.symmetric(horizontal: 80),
      borderRadius: BorderRadius.circular(8),
      flushbarPosition: FlushbarPosition.TOP,
    ).show(context);
  });
}
 else {
      print('Failed to save No of Pax:');
    }
}



void _transfertable(BuildContext context, dynamic tranid) async {
  final uri = Uri.parse('$baseUrl/tablelist2');
  final res = await http.get(uri);

  if (res.statusCode != 200) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load tables')),
    );
    return;
  }

  final data = json.decode(res.body);
  final List<Map<String, dynamic>> tablelist =
      List<Map<String, dynamic>>.from(data['tables'] ?? []);
  String? selectable;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              'Transfer Table',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Please select a table:'),
                const SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectable,
                      hint: Text('Select Table'),
                      isExpanded: true,
                      items: tablelist.map<DropdownMenuItem<String>>((table) {
                        return DropdownMenuItem<String>(
                          value: table['id'].toString(),
                          child: Text(table['name'], style: TextStyle(fontSize: 12)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectable = newValue;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () async {
                  if (selectable != null) {
                    await _transfertablenow(selectable, tranid);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select a table')),
                    );
                  }
                },
                child: Text('Submit'),
              ),
            ],
          );
        },
      );
    },
  );
}














}







Future<void> _noOfPax({
  required dynamic numpax,
  required dynamic transactionId,
}) async {
  final uri = Uri.parse('$baseUrl/savenumberofpax').replace(queryParameters: {
    'numpax': numpax.toString(),
    'transaction_id': transactionId.toString(),
  });

  final response = await http.get(uri);

  if (response.statusCode == 200) {
    print('No of Pax saved successfully for transaction $transactionId');
  } else {
    print('Failed to save No of Pax:');
  }
}



class EditNumberOfPax extends StatefulWidget {
  final int initialValue;
  final dynamic transactionId;

  const EditNumberOfPax({super.key, 
  required this.initialValue,
  required this.transactionId
  });

  @override
  State<EditNumberOfPax> createState() => _EditNumberOfPaxState();
}

class _EditNumberOfPaxState extends State<EditNumberOfPax> {
  late TextEditingController _controller;
   bool isLoading = false;


  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());

  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

Future<void> _handleSubmit() async
    {
  
    final input = int.tryParse(_controller.text);
    if (input != null && input > 0) {
    setState(() {isLoading = true;});
    
    await _noOfPax(
    numpax: input,
    transactionId: widget.transactionId,
    );
    setState(() {isLoading = false;});

    Navigator.of(context).pop(input); 
     
    }

  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
        decoration: const InputDecoration(
          labelText: 'Enter number of pax',
        ),
      ),
      actions: [
         isLoading
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
        : TextButton(
          onPressed: () => Navigator.of(context).pop(), // Cancel
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSubmit,
          // {
          //   final input = int.tryParse(_controller.text);
          //   if (input != null && input > 0) {
          //     Navigator.of(context).pop(input); // Return new value
          //   }
          // },
          
          child: const Text('Save'),
        ),
      ],
    );
  }
}
