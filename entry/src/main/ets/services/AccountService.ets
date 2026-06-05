import { STUDENT_ACCOUNTS } from '../data/AccountData';
import { StudentAccount, User } from '../models/FaceCheckModels';

export class AccountService {
  static login(studentId: string, password: string): StudentAccount | undefined {
    return STUDENT_ACCOUNTS.find((account: StudentAccount) => {
      return account.studentId === studentId && account.password === password;
    });
  }

  static userByStudentId(studentId: string): User | undefined {
    const account = STUDENT_ACCOUNTS.find((item: StudentAccount) => item.studentId === studentId);
    return account ? account.user : undefined;
  }
}
