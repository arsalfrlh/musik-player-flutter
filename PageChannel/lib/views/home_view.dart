import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:toko/viewmodels/navigation_viewmodel.dart';
import 'package:toko/views/detail_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    Future.microtask((){
      final navigatorVM = Provider.of<NavigationViewmodel>(context, listen: false);
      navigatorVM.initListener();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationViewmodel>(
      builder: (_, vm, __){
        if(vm.action == 'changePage' && vm.currentPageData != null){
          WidgetsBinding.instance.addPostFrameCallback((_){
            Navigator.push(context, MaterialPageRoute(builder: (_) => DetailView(pageData: vm.currentPageData!)));
            vm.clearAction();
          });
        }

        return Scaffold(
          appBar: AppBar(title: Text("Home View"), backgroundColor: Colors.blue,),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () => vm.requestPage("page1"),
                  child: const Text("Go Page 1"),
                ),
                ElevatedButton(
                  onPressed: () => vm.requestPage("page2"),
                  child: const Text("Go Page 2"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}