export class Course {
  id: number = 0;
  name: string = '';
  teacher: string = '';
  location: string = '';
  dayOfWeek: number = 1;
  startMin: number = 480;
  endMin: number = 525;
  startWeek: number = 1;
  endWeek: number = 20;
  weekType: number = 0;
  color: string = '#4F8DF5';

  constructor() {
  }
}