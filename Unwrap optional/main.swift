import Foundation

struct User{
    let name : String?
    let age : Int?
}

let user = User(name: "Raghav", age: nil)

//if let : downside : it can have a parameter of loop or many nested so use only for one liners otherwise use guard let
//if let age = user.age{
//    print("Your age is \(age)")
//}else{
//    print("Age not provided")
//}


//guard let: one of the feature is early exit
//func check(age: Int?){
//    guard let age else {
//        print("Age is nil")
//        return
//    }
//    if age > 20{
//        print("Age is greater than 20")
//    }
//}

//check(age: user.age)

//nil coalescing: grater to provide an easy defalt value
//let age = user.age ?? 1
//let name = user.name ?? "Not Given"
//print(age)
//print(name)
//
//force unwraping: never force unwrap
//let age = user.age!
//print(age)

//optional chaining
var optionalUser : User?
let name = optionalUser?.name ?? "Not Given"

if let newName=optionalUser?.name{
    print(newName)
}
